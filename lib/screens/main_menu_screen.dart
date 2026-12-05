import 'package:flutter/material.dart';
import '../data/stories_data.dart';
import '../models/story.dart';
import '../services/custom_stories_service.dart';
import '../services/library_service.dart';
import '../services/music_service.dart';
import '../theme/app_theme.dart';
import 'learning_screen.dart';
import 'parental_gate_screen.dart';
import 'settings_screen.dart';
import 'story_options_screen.dart';
import '../widgets/brush_button.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});
  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  final _music = MusicService();
  final _sound = SoundSettingsService();
  final _library = LibraryService();
  List<Story> _custom = [];
  Set<String> _favorites = {};
  bool _soundEnabled = true;

  @override
  void initState() {
    super.initState();
    _load();
    _playMenuMusic();
  }

  Future<void> _playMenuMusic() async {
    _soundEnabled = await _sound.isSoundEnabled();
    if (_soundEnabled) await _music.playLoop('music/menu.wav');
  }

  Future<void> _load() async {
    final custom = await CustomStoriesService().loadCustomStories();
    final favs = await _library.getFavorites();
    if (mounted) setState(() { _custom = custom; _favorites = favs; });
  }

  @override
  void dispose() { _music.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final stories = [...initialStories, ..._custom];
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [AppColors.crema, AppColors.amarilloMantequilla, AppColors.rosa])),
        child: SafeArea(child: Column(children: [
          const SizedBox(height: 12),
          const Text('Cuentalia', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.marronTexto)),
          const Text('Elige un cuento para leer', style: TextStyle(color: AppColors.marronSuave)),
          const SizedBox(height: 16),
          Expanded(child: PageView.builder(
            controller: PageController(viewportFraction: 0.82),
            itemCount: stories.length,
            itemBuilder: (context, i) {
              final s = stories[i];
              return Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8), child: GestureDetector(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => StoryOptionsScreen(story: s))),
                child: Container(
                  decoration: BoxDecoration(color: AppColors.papel, borderRadius: BorderRadius.circular(24), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 6))]),
                  child: Column(children: [
                    Expanded(child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(24)), child: s.coverAssetPath != null ? Container(color: AppColors.papel, child: Image.asset(s.coverAssetPath!, fit: BoxFit.contain, width: double.infinity)) : Container(color: AppColors.verdeMenta, child: const Center(child: Icon(Icons.auto_stories, size: 64, color: AppColors.marronTexto))))),
                    Padding(padding: const EdgeInsets.all(16), child: Column(children: [
                      Text(s.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.marronTexto)),
                      const SizedBox(height: 6),
                      Text(s.description, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppColors.marronSuave)),
                      const SizedBox(height: 8),
                      Text('${s.category} · ${s.ageMin}-${s.ageMax} años · ${s.pages.length} páginas', style: const TextStyle(fontSize: 12, color: AppColors.dorado)),
                    ])),
                  ]),
                ),
              ));
            },
          )),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), child: Column(children: [
            Row(children: [
              Expanded(child: Center(child: BrushButton(label: 'Ajustes', color: BrushColors.at(1), icon: Icons.settings, onPressed: () async { await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())); _playMenuMusic(); }))),
              const SizedBox(width: 10),
              Expanded(child: Center(child: BrushButton(label: 'Aprendizaje', color: BrushColors.at(2), icon: Icons.school, onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LearningScreen()))))),
            ]),
            const SizedBox(height: 10),
            Center(child: BrushButton(label: 'Área de adultos', color: BrushColors.at(3), icon: Icons.lock_outline, onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ParentalGateScreen())))),
          ])),
        ])),
      ),
    );
  }
}
