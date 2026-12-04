import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/narrator.dart';

class RecordingEntry {
  final String narratorId;
  final String narratorName;
  final String path;
  const RecordingEntry({required this.narratorId, required this.narratorName, required this.path});
  Map<String, dynamic> toJson() => {'narratorId': narratorId, 'narratorName': narratorName, 'path': path};
  factory RecordingEntry.fromJson(Map<String, dynamic> j) => RecordingEntry(narratorId: j['narratorId'] as String? ?? '', narratorName: j['narratorName'] as String? ?? '', path: j['path'] as String? ?? '');
}

class NarrationService {
  static const _narratorsKey = 'cuentalia_narrators';
  static const _recordingsPrefix = 'cuentalia_rec_';
  static const _narratorForPrefix = 'cuentalia_rec_narrator_';
  static const _listPrefix = 'cuentalia_rec_list_';
  static const _storyNarratorsPrefix = 'cuentalia_story_narrators_';
  final AudioRecorder _recorder = AudioRecorder();

  Future<List<Narrator>> getNarrators() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_narratorsKey);
      if (raw == null || raw.isEmpty) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => Narrator.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) { return []; }
  }

  Future<void> addNarrator(String name) async {
    final prefs = await SharedPreferences.getInstance();
    final narrators = await getNarrators();
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    narrators.add(Narrator(id: id, name: name.trim()));
    await prefs.setString(_narratorsKey, jsonEncode(narrators.map((n) => n.toJson()).toList()));
  }

  Future<void> deleteNarrator(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final narrators = await getNarrators();
    narrators.removeWhere((n) => n.id == id);
    await prefs.setString(_narratorsKey, jsonEncode(narrators.map((n) => n.toJson()).toList()));
  }

  Future<bool> hasMicPermission() async {
    try { return await _recorder.hasPermission(); } catch (_) { return false; }
  }

  Future<Directory> _narrationDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/narrations');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<String> tempRecordingPath() async {
    final dir = await _narrationDir();
    return '${dir.path}/temp_recording.m4a';
  }

  Future<void> startRecording(String tempPath) async {
    if (await _recorder.isRecording()) return;
    await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: tempPath);
  }

  Future<String?> stopRecording() async => await _recorder.stop();
  Future<bool> isRecording() => _recorder.isRecording();
  Future<void> disposeRecorder() async { try { await _recorder.dispose(); } catch (_) {} }

  // --- Multi-voice support (max 3 narrators per story) ---
  Future<List<Narrator>> getStoryNarrators(String storyId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_storyNarratorsPrefix$storyId');
      if (raw == null || raw.isEmpty) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => Narrator.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) { return []; }
  }

  Future<bool> canAddNarrator(String storyId, String narratorId) async {
    final list = await getStoryNarrators(storyId);
    if (list.any((n) => n.id == narratorId)) return true;
    return list.length < 3;
  }

  Future<void> _registerStoryNarrator(String storyId, Narrator narrator) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getStoryNarrators(storyId);
    if (!list.any((n) => n.id == narrator.id)) {
      list.add(narrator);
      await prefs.setString('$_storyNarratorsPrefix$storyId', jsonEncode(list.map((n) => n.toJson()).toList()));
    }
  }

  Future<void> saveRecording({required String storyId, required int pageIndex, required String tempPath, required String narratorName, String? narratorId}) async {
    final dir = await _narrationDir();
    final nid = narratorId ?? narratorName;
    final finalPath = '${dir.path}/${storyId}_p${pageIndex}_$nid.m4a';
    final tempFile = File(tempPath);
    if (await tempFile.exists()) {
      final dest = File(finalPath);
      if (await dest.exists()) await dest.delete();
      await tempFile.copy(finalPath);
    }
    final prefs = await SharedPreferences.getInstance();
    // legacy single key
    await prefs.setString('$_recordingsPrefix${storyId}_$pageIndex', finalPath);
    await prefs.setString('$_narratorForPrefix${storyId}_$pageIndex', narratorName);
    // multi list
    final listKey = '$_listPrefix${storyId}_$pageIndex';
    List<RecordingEntry> entries = [];
    final raw = prefs.getString(listKey);
    if (raw != null && raw.isNotEmpty) {
      try { entries = (jsonDecode(raw) as List).map((e) => RecordingEntry.fromJson(e as Map<String, dynamic>)).toList(); } catch (_) {}
    }
    entries.removeWhere((e) => e.narratorId == nid);
    entries.add(RecordingEntry(narratorId: nid, narratorName: narratorName, path: finalPath));
    await prefs.setString(listKey, jsonEncode(entries.map((e) => e.toJson()).toList()));
    await _registerStoryNarrator(storyId, Narrator(id: nid, name: narratorName));
  }

  Future<List<RecordingEntry>> getRecordings(String storyId, int pageIndex) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_listPrefix${storyId}_$pageIndex');
      if (raw != null && raw.isNotEmpty) {
        final entries = (jsonDecode(raw) as List).map((e) => RecordingEntry.fromJson(e as Map<String, dynamic>)).toList();
        // filter existing files
        final filtered = <RecordingEntry>[];
        for (final e in entries) { if (await File(e.path).exists()) filtered.add(e); }
        return filtered;
      }
      // legacy fallback
      final path = prefs.getString('$_recordingsPrefix${storyId}_$pageIndex');
      final name = prefs.getString('$_narratorForPrefix${storyId}_$pageIndex');
      if (path != null && name != null && await File(path).exists()) {
        return [RecordingEntry(narratorId: name, narratorName: name, path: path)];
      }
      return [];
    } catch (_) { return []; }
  }

  Future<String?> getRecordingPath(String storyId, int pageIndex, {String? narratorId}) async {
    final entries = await getRecordings(storyId, pageIndex);
    if (entries.isEmpty) return null;
    if (narratorId != null) {
      for (final e in entries) { if (e.narratorId == narratorId) return e.path; }
      return null;
    }
    return entries.first.path;
  }

  Future<String?> getNarratorName(String storyId, int pageIndex, {String? narratorId}) async {
    final entries = await getRecordings(storyId, pageIndex);
    if (entries.isEmpty) return null;
    if (narratorId != null) {
      for (final e in entries) { if (e.narratorId == narratorId) return e.narratorName; }
      return null;
    }
    return entries.first.narratorName;
  }

  Future<void> deleteRecording(String storyId, int pageIndex, {String? narratorId}) async {
    final prefs = await SharedPreferences.getInstance();
    if (narratorId == null) {
      final entries = await getRecordings(storyId, pageIndex);
      for (final e in entries) { final f = File(e.path); if (await f.exists()) await f.delete(); }
      await prefs.remove('$_listPrefix${storyId}_$pageIndex');
      await prefs.remove('$_recordingsPrefix${storyId}_$pageIndex');
      await prefs.remove('$_narratorForPrefix${storyId}_$pageIndex');
    } else {
      final entries = await getRecordings(storyId, pageIndex);
      final target = entries.where((e) => e.narratorId == narratorId).toList();
      for (final e in target) { final f = File(e.path); if (await f.exists()) await f.delete(); }
      entries.removeWhere((e) => e.narratorId == narratorId);
      await prefs.setString('$_listPrefix${storyId}_$pageIndex', jsonEncode(entries.map((e) => e.toJson()).toList()));
    }
  }
}
