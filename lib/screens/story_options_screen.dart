import 'package:flutter/material.dart';
import '../models/story.dart';
import '../services/narration_service.dart';
import '../services/video_cache.dart';
import '../theme/app_theme.dart';
import '../widgets/brush_button.dart';
import 'reader_screen.dart';
import 'recording_screen.dart';
import 'recordings_list_screen.dart';

class StoryOptionsScreen extends StatefulWidget {
  final Story story;
  const StoryOptionsScreen({super.key, required this.story});
  @override
  State<StoryOptionsScreen> createState() => _StoryOptionsScreenState();
}

class _StoryOptionsScreenState extends State<StoryOptionsScreen> {
  final _service = NarrationService();
  List<dynamic> _narrators = [];

  @override
  void initState() { super.initState(); _load(); _preloadVideos(); }

  // Precargar los videos mientras Sofia elige cómo leer, para que al
  // abrir el cuento ya estén listos y no se vea la imagen estática
  // ni un instante al cambiar de hoja.
  void _preloadVideos() {
    if (widget.story.id == 'ardilla-semilla-magica') {
      VideoCache.preloadAll([
        'assets/animations/ardilla_page1.mp4',
        'assets/animations/ardilla_page2.mp4',
        'assets/animations/ardilla_page3.mp4',
        'assets/animations/ardilla_page4.mp4',
        'assets/animations/ardilla_page5.mp4',
        'assets/animations/ardilla_page6.mp4',
      ]);
    }
  }

  Future<void> _load() async {
    final list = await _service.getStoryNarrators(widget.story.id);
    if (mounted) setState(() => _narrators = list);
  }

  Future<void> _readWithVoice() async {
    final narrators = await _service.getStoryNarrators(widget.story.id);
    if (!mounted) return;
    if (narrators.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Todavía no hay voces grabadas para este cuento.')));
      return;
    }
    showModalBottomSheet(context: context, builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Padding(padding: EdgeInsets.all(16), child: Text('Elige una voz para leer', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
      ...narrators.map((n) => ListTile(leading: const Icon(Icons.record_voice_over), title: Text(n.name), onTap: () {
        Navigator.of(ctx).pop();
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReaderScreen(story: widget.story, selectedNarratorId: n.id)));
      })),
    ])));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.story.title)),
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [AppColors.crema, AppColors.rosa])),
        child: ListView(padding: const EdgeInsets.all(20), children: [
          if (widget.story.coverAssetPath != null) ClipRRect(borderRadius: BorderRadius.circular(20), child: Container(color: AppColors.papel, child: Image.asset(widget.story.coverAssetPath!, height: 220, fit: BoxFit.contain, width: double.infinity))),
          const SizedBox(height: 16),
          Text(widget.story.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.marronTexto)),
          const SizedBox(height: 6),
          Text(widget.story.description, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.marronSuave)),
          const SizedBox(height: 24),
          Center(child: BrushButton(label: 'Grabar narración', color: BrushColors.at(0), icon: Icons.mic, onPressed: () async { await Navigator.of(context).push(MaterialPageRoute(builder: (_) => RecordingScreen(initialStory: widget.story))); _load(); })),
          const SizedBox(height: 12),
          Center(child: BrushButton(label: 'Leer con voz familiar', color: BrushColors.at(1), icon: Icons.record_voice_over, onPressed: _readWithVoice)),
          const SizedBox(height: 12),
          Center(child: BrushButton(label: 'Yo puedo solo/a', color: BrushColors.at(2), icon: Icons.menu_book, onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReaderScreen(story: widget.story, soloMode: true))))),
          const SizedBox(height: 12),
          Center(child: BrushButton(label: 'Mira las grabaciones', color: BrushColors.at(4), icon: Icons.library_music, onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => RecordingsListScreen(story: widget.story))))),
          const SizedBox(height: 16),
          Text(_narrators.isEmpty ? 'Voces grabadas: 0 de 3' : 'Voces grabadas: ${_narrators.length} de 3 (${_narrators.map((n) => n.name).join(', ')})', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.marronSuave, fontSize: 13)),
        ]),
      ),
    );
  }
}
