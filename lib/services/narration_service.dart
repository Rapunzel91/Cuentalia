import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/narrator.dart';

class NarrationService {
  static const _narratorsKey = 'cuentalia_narrators';
  static const _recordingsPrefix = 'cuentalia_rec_';
  static const _narratorForPrefix = 'cuentalia_rec_narrator_';
  final AudioRecorder _recorder = AudioRecorder();

  Future<List<Narrator>> getNarrators() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_narratorsKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Narrator.fromJson(e as Map<String, dynamic>)).toList();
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

  Future<bool> hasMicPermission() => _recorder.hasPermission();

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
  Future<void> disposeRecorder() async => await _recorder.dispose();

  Future<void> saveRecording({required String storyId, required int pageIndex, required String tempPath, required String narratorName}) async {
    final dir = await _narrationDir();
    final finalPath = '${dir.path}/${storyId}_p$pageIndex.m4a';
    final tempFile = File(tempPath);
    if (await tempFile.exists()) {
      final dest = File(finalPath);
      if (await dest.exists()) await dest.delete();
      await tempFile.copy(finalPath);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_recordingsPrefix${storyId}_$pageIndex', finalPath);
    await prefs.setString('$_narratorForPrefix${storyId}_$pageIndex', narratorName);
  }

  Future<String?> getRecordingPath(String storyId, int pageIndex) async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('$_recordingsPrefix${storyId}_$pageIndex');
    if (path == null) return null;
    if (!await File(path).exists()) return null;
    return path;
  }

  Future<String?> getNarratorName(String storyId, int pageIndex) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_narratorForPrefix${storyId}_$pageIndex');
  }

  Future<void> deleteRecording(String storyId, int pageIndex) async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('$_recordingsPrefix${storyId}_$pageIndex');
    if (path != null) {
      final f = File(path);
      if (await f.exists()) await f.delete();
    }
    await prefs.remove('$_recordingsPrefix${storyId}_$pageIndex');
    await prefs.remove('$_narratorForPrefix${storyId}_$pageIndex');
  }
}
