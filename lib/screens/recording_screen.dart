import 'dart:async';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import '../data/stories_data.dart';
import '../models/narrator.dart';
import '../models/story.dart';
import '../services/music_service.dart';
import '../services/narration_service.dart';
import '../theme/app_theme.dart';
import '../widgets/brush_button.dart';
import 'narrators_screen.dart';

class RecordingScreen extends StatefulWidget {
  final Story? initialStory;
  const RecordingScreen({super.key, this.initialStory});
  @override
  State<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends State<RecordingScreen> {
  final _service = NarrationService();
  final _player = AudioPlayer();
  final _music = MusicService();
  late Story _story;
  int _pageIndex = 0;
  List<Story> _stories = [];
  List<Narrator> _narrators = [];
  Narrator? _selectedNarrator;
  bool _isRecording = false;
  bool _hasTemp = false;
  String? _tempPath;
  Timer? _timer;
  int _seconds = 0;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Detener la música del menú al entrar a grabar, para que al
    // escuchar la grabación no suene la música encima.
    _music.stop();
    _story = widget.initialStory ?? initialStories.first;
    // Lista sin duplicados por id: initialStories crea instancias nuevas
    // en cada acceso, así que el dropdown debe usar el id (String) como
    // valor, no el objeto Story (si no, Flutter lanza la pantalla roja
    // de DropdownButton: "exactly one item with value").
    final seen = <String>{};
    _stories = [];
    for (final s in initialStories) {
      if (seen.add(s.id)) _stories.add(s);
    }
    if (widget.initialStory != null && seen.add(widget.initialStory!.id)) {
      _stories.insert(0, widget.initialStory!);
    }
    _loadNarrators();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _player.dispose();
    _service.disposeRecorder();
    // Al salir de grabar, volver a la música del menú si está activada.
    SoundSettingsService().isSoundEnabled().then((enabled) {
      if (enabled) _music.playLoop('music/menu.wav');
    });
    super.dispose();
  }

  Future<void> _loadNarrators() async {
    try {
      final list = await _service.getNarrators();
      if (mounted) setState(() {
        _narrators = list;
        _selectedNarrator = list.isNotEmpty ? list.first : null;
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() { _loading = false; _error = 'No se pudieron cargar los narradores. Intenta de nuevo.'; });
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _toggleRecord() async {
    try {
      if (_isRecording) {
        final path = await _service.stopRecording();
        _timer?.cancel();
        if (mounted) setState(() { _isRecording = false; _hasTemp = path != null; _tempPath = path; });
      } else {
        final ok = await _service.hasMicPermission();
        if (!ok) { _showError('Necesitamos permiso del micrófono para grabar. Revisa los permisos de la app.'); return; }
        final temp = await _service.tempRecordingPath();
        await _service.startRecording(temp);
        if (mounted) setState(() { _isRecording = true; _hasTemp = false; _seconds = 0; _tempPath = temp; });
        _timer = Timer.periodic(const Duration(seconds: 1), (_) { if (mounted) setState(() => _seconds++); });
      }
    } catch (e) {
      _timer?.cancel();
      if (mounted) setState(() => _isRecording = false);
      _showError('No se pudo grabar en este momento. Intenta de nuevo.');
    }
  }

  Future<void> _preview() async {
    try {
      if (_tempPath == null) return;
      await _player.stop();
      await _player.play(DeviceFileSource(_tempPath!));
    } catch (_) { _showError('No se pudo escuchar la grabación.'); }
  }

  Future<void> _save() async {
    try {
      if (_tempPath == null || _selectedNarrator == null) return;
      final canAdd = await _service.canAddNarrator(_story.id, _selectedNarrator!.id);
      if (!canAdd) { _showError('Este cuento ya tiene 3 voces grabadas. No se puede agregar una cuarta voz.'); return; }
      await _service.saveRecording(storyId: _story.id, pageIndex: _pageIndex, tempPath: _tempPath!, narratorName: _selectedNarrator!.name, narratorId: _selectedNarrator!.id);
      if (mounted) {
        setState(() => _hasTemp = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Grabación guardada para la página ${_pageIndex + 1} con la voz de ${_selectedNarrator!.name}.')));
      }
    } catch (_) { _showError('No se pudo guardar la grabación.'); }
  }

  Future<void> _rerecord() async {
    try {
      if (_tempPath != null) {
        final f = File(_tempPath!);
        if (await f.exists()) await f.delete();
      }
    } catch (_) {}
    if (mounted) setState(() { _hasTemp = false; _tempPath = null; _seconds = 0; });
  }

  String get _time => '${(_seconds ~/ 60).toString().padLeft(2, '0')}:${(_seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    if (_loading) return Scaffold(appBar: AppBar(title: const Text('Grabar narración')), body: const Center(child: CircularProgressIndicator()));
    if (_error != null) return Scaffold(appBar: AppBar(title: const Text('Grabar narración')), body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [Text(_error!, textAlign: TextAlign.center), const SizedBox(height: 12), BrushButton(label: 'Reintentar', color: BrushColors.at(0), onPressed: () { setState(() { _loading = true; _error = null; }); _loadNarrators(); })]))));
    final page = _story.pages[_pageIndex];
    return Scaffold(
      appBar: AppBar(title: const Text('Grabar narración')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Un adulto graba su voz real, página por página. Sin clonación de voz. Las grabaciones se guardan privadas en este dispositivo. Máximo 3 voces por cuento.',
              style: TextStyle(color: AppColors.marronSuave)),
          const SizedBox(height: 12),
          const Center(child: Text('🎤 Habla fuerte y claro', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.marronTexto))),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _story.id,
            decoration: const InputDecoration(labelText: 'Cuento', border: OutlineInputBorder()),
            items: _stories.map((s) => DropdownMenuItem(value: s.id, child: Text(s.title))).toList(),
            onChanged: (v) {
              if (v != null) {
                final s = _stories.firstWhere((e) => e.id == v);
                setState(() { _story = s; _pageIndex = 0; _hasTemp = false; });
              }
            },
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
            DropdownButtonFormField<String>(
              value: _selectedNarrator?.id,
              decoration: const InputDecoration(labelText: 'Narrador', border: OutlineInputBorder()),
              items: _narrators.map((n) => DropdownMenuItem(value: n.id, child: Text(n.name))).toList(),
              onChanged: (v) => setState(() => _selectedNarrator = v == null ? null : _narrators.firstWhere((n) => n.id == v)),
            ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Texto a narrar:', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.marronTexto)),
                const SizedBox(height: 8),
                Text(page.text, style: const TextStyle(fontSize: 16, height: 1.4)),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          Center(child: Text(_isRecording ? 'Grabando… $_time' : (_hasTemp ? 'Grabación lista $_time' : 'Listo para grabar'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
          const SizedBox(height: 12),
          Center(child: BrushButton(label: _isRecording ? 'Detener grabación' : 'Grabar', color: BrushColors.at(0), icon: _isRecording ? Icons.stop : Icons.mic, onPressed: _narrators.isEmpty ? null : _toggleRecord)),
          if (_hasTemp) ...[
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: OutlinedButton.icon(icon: const Icon(Icons.play_arrow), label: const Text('Escuchar'), onPressed: _preview)),
              const SizedBox(width: 8),
              Expanded(child: OutlinedButton.icon(icon: const Icon(Icons.refresh), label: const Text('Regrabar'), onPressed: _rerecord)),
            ]),
            const SizedBox(height: 12),
            Center(child: BrushButton(label: 'Guardar grabación', color: BrushColors.at(1), icon: Icons.save, onPressed: _save)),
          ],
        ],
      ),
    );
  }
}
