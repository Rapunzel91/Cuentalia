import 'dart:async';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import '../data/stories_data.dart';
import '../models/narrator.dart';
import '../models/story.dart';
import '../services/narration_service.dart';
import '../theme/app_theme.dart';
import 'narrators_screen.dart';

// Pantalla de grabación por página - Etapa 4
class RecordingScreen extends StatefulWidget {
  const RecordingScreen({super.key});
  @override
  State<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends State<RecordingScreen> {
  final _service = NarrationService();
  final _player = AudioPlayer();
  Story _story = initialStories.first;
  int _pageIndex = 0;
  List<Narrator> _narrators = [];
  Narrator? _selectedNarrator;
  bool _isRecording = false;
  bool _hasTemp = false;
  String? _tempPath;
  Timer? _timer;
  int _seconds = 0;
  bool _loading = true;

  @override
  void initState() { super.initState(); _loadNarrators(); }

  @override
  void dispose() {
    _timer?.cancel();
    _player.dispose();
    _service.disposeRecorder();
    super.dispose();
  }

  Future<void> _loadNarrators() async {
    final list = await _service.getNarrators();
    if (mounted) setState(() {
      _narrators = list;
      _selectedNarrator = list.isNotEmpty ? list.first : null;
      _loading = false;
    });
  }

  Future<void> _toggleRecord() async {
    if (_isRecording) {
      final path = await _service.stopRecording();
      _timer?.cancel();
      setState(() { _isRecording = false; _hasTemp = path != null; _tempPath = path; });
    } else {
      final ok = await _service.hasMicPermission();
      if (!ok) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Necesitamos permiso del micrófono para grabar.')));
        return;
      }
      final temp = await _service.tempRecordingPath();
      await _service.startRecording(temp);
      setState(() { _isRecording = true; _hasTemp = false; _seconds = 0; _tempPath = temp; });
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _seconds++);
      });
    }
  }

  Future<void> _preview() async {
    if (_tempPath == null) return;
    await _player.stop();
    await _player.play(DeviceFileSource(_tempPath!));
  }

  Future<void> _save() async {
    if (_tempPath == null || _selectedNarrator == null) return;
    await _service.saveRecording(storyId: _story.id, pageIndex: _pageIndex, tempPath: _tempPath!, narratorName: _selectedNarrator!.name);
    setState(() => _hasTemp = false);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Grabación guardada para la página ${_pageIndex + 1} con la voz de ${_selectedNarrator!.name}.')));
  }

  Future<void> _rerecord() async {
    if (_tempPath != null) {
      final f = File(_tempPath!);
      if (await f.exists()) await f.delete();
    }
    setState(() { _hasTemp = false; _tempPath = null; _seconds = 0; });
  }

  String get _time => '${(_seconds ~/ 60).toString().padLeft(2, '0')}:${(_seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final page = _story.pages[_pageIndex];
    return Scaffold(
      appBar: AppBar(title: const Text('Grabar narración')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Un adulto graba su voz real, página por página. Sin clonación de voz. Las grabaciones se guardan privadas en este dispositivo.',
                    style: TextStyle(color: AppColors.marronSuave)),
                const SizedBox(height: 16),
                DropdownButtonFormField<Story>(
                  value: _story,
                  decoration: const InputDecoration(labelText: 'Cuento', border: OutlineInputBorder()),
                  items: initialStories.map((s) => DropdownMenuItem(value: s, child: Text(s.title))).toList(),
                  onChanged: (v) { if (v != null) setState(() { _story = v; _pageIndex = 0; _hasTemp = false; }); },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: _pageIndex,
                  decoration: const InputDecoration(labelText: 'Página', border: OutlineInputBorder()),
                  items: List.generate(_story.pages.length, (i) => DropdownMenuItem(value: i, child: Text('Página ${i + 1}'))),
                  onChanged: (v) { if (v != null) setState(() { _pageIndex = v; _hasTemp = false; }); },
                ),
                const SizedBox(height: 12),
                if (_narrators.isEmpty)
                  Card(child: ListTile(
                    title: const Text('Primero crea un narrador'),
                    subtitle: const Text('Ej. Mamá, Papá, Abuela'),
                    trailing: TextButton(onPressed: () async { await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NarratorsScreen())); _loadNarrators(); }, child: const Text('Crear')),
                  ))
                else
                  DropdownButtonFormField<Narrator>(
                    value: _selectedNarrator,
                    decoration: const InputDecoration(labelText: 'Narrador', border: OutlineInputBorder()),
                    items: _narrators.map((n) => DropdownMenuItem(value: n, child: Text(n.name))).toList(),
                    onChanged: (v) => setState(() => _selectedNarrator = v),
                  ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Texto a narrar:', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.marronTexto)),
                      const SizedBox(height: 8),
                      Text(page.text, style: const TextStyle(fontSize: 16, height: 1.4)),
                    ]),
                  ),
                ),
                const SizedBox(height: 16),
                Center(child: Text(_isRecording ? 'Grabando… $_time' : (_hasTemp ? 'Grabación lista $_time' : 'Listo para grabar'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  icon: Icon(_isRecording ? Icons.stop : Icons.mic),
                  label: Text(_isRecording ? 'Detener grabación' : 'Grabar'),
                  onPressed: _narrators.isEmpty ? null : _toggleRecord,
                ),
                if (_hasTemp) ...[
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: OutlinedButton.icon(icon: const Icon(Icons.play_arrow), label: const Text('Escuchar'), onPressed: _preview)),
                    const SizedBox(width: 8),
                    Expanded(child: OutlinedButton.icon(icon: const Icon(Icons.refresh), label: const Text('Regrabar'), onPressed: _rerecord)),
                  ]),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(icon: const Icon(Icons.save), label: const Text('Guardar grabación'), onPressed: _save),
                ],
              ],
            ),
    );
  }
}
