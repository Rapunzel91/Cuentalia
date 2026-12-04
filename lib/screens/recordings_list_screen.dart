import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import '../models/story.dart';
import '../services/narration_service.dart';
import '../theme/app_theme.dart';

class RecordingsListScreen extends StatefulWidget {
  final Story story;
  const RecordingsListScreen({super.key, required this.story});
  @override
  State<RecordingsListScreen> createState() => _RecordingsListScreenState();
}

class _RecordingsListScreenState extends State<RecordingsListScreen> {
  final _service = NarrationService();
  final _player = AudioPlayer();
  Map<int, List<RecordingEntry>> _data = {};
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _player.dispose(); super.dispose(); }

  Future<void> _load() async {
    final map = <int, List<RecordingEntry>>{};
    for (int i = 0; i < widget.story.pages.length; i++) {
      final entries = await _service.getRecordings(widget.story.id, i);
      if (entries.isNotEmpty) map[i] = entries;
    }
    if (mounted) setState(() { _data = map; _loading = false; });
  }

  Future<void> _play(String path) async {
    try { await _player.stop(); await _player.play(DeviceFileSource(path)); } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se pudo reproducir esta grabación.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mira las grabaciones')),
      body: _loading ? const Center(child: CircularProgressIndicator()) : _data.isEmpty
        ? const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('Todavía no hay grabaciones para este cuento.\nUn adulto puede grabar hasta 3 voces por cuento.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.marronSuave))))
        : ListView(padding: const EdgeInsets.all(16), children: _data.entries.map((e) {
            return Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Página ${e.key + 1}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.marronTexto)),
              const SizedBox(height: 8),
              ...e.value.map((r) => ListTile(leading: const Icon(Icons.play_circle, color: AppColors.dorado), title: Text(r.narratorName), subtitle: Text(r.path.split('/').last), trailing: IconButton(icon: const Icon(Icons.play_arrow), onPressed: () => _play(r.path)))),
            ])));
          }).toList()),
    );
  }
}
