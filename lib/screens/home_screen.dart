import 'package:flutter/material.dart';
import '../data/stories_data.dart';
import '../models/story.dart';
import '../services/custom_stories_service.dart';
import '../services/library_service.dart';
import '../theme/app_theme.dart';
import '../widgets/story_card.dart';
import 'learning_screen.dart';
import 'parental_gate_screen.dart';
import 'library_screen.dart';
import 'reader_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _library = LibraryService();
  Story? _lastStory;
  int _lastPage = 0;
  Set<String> _favorites = {};
  List<Story> _customStories = [];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final id = await _library.getLastStoryId();
    final page = await _library.getLastPage();
    final favs = await _library.getFavorites();
    final custom = await CustomStoriesService().loadCustomStories();
    Story? story;
    if (id != null) {
      for (final s in initialStories) { if (s.id == id) story = s; }
    }
    if (mounted) setState(() { _lastStory = story; _lastPage = page; _favorites = favs; _customStories = custom; });
  }

  @override
  Widget build(BuildContext context) {
    final stories = initialStories;
    final favoriteStories = stories.where((s) => _favorites.contains(s.id)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Cuentalia')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppColors.amarilloMantequilla, borderRadius: BorderRadius.circular(20)),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Cuentalia', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.marronTexto)),
              SizedBox(height: 4),
              Text('Cuentos que cobran vida con tu voz', style: TextStyle(fontSize: 16, color: AppColors.marronSuave)),
            ]),
          ),
          const SizedBox(height: 16),
          if (_lastStory != null) ...[
            Card(
              child: ListTile(
                leading: const Icon(Icons.play_circle, color: AppColors.dorado, size: 36),
                title: const Text('Continuar leyendo', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${_lastStory!.title} · Página ${_lastPage + 1}'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () async {
                  await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReaderScreen(story: _lastStory!, initialPage: _lastPage)));
                  _load();
                },
              ),
            ),
            const SizedBox(height: 12),
          ],
          ElevatedButton.icon(
            icon: const Icon(Icons.menu_book),
            label: const Text('Ir a la biblioteca'),
            onPressed: () async { await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LibraryScreen())); _load(); },
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(icon: const Icon(Icons.lock_outline), label: const Text('Área de adultos'), onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ParentalGateScreen()))),
          const SizedBox(height: 12),
          OutlinedButton.icon(icon: const Icon(Icons.school), label: const Text('Aprendizaje'), onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LearningScreen()))),
          const SizedBox(height: 12),
          if (_customStories.isNotEmpty) ...[
            const SizedBox(height: 24),
            const Text('Mis cuentos personalizados', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.marronTexto)),
            const SizedBox(height: 12),
            ..._customStories.map((s) => Padding(padding: const EdgeInsets.only(bottom: 12), child: StoryCard(story: s, onTap: () async { await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReaderScreen(story: s))); _load(); }))),
          ],
          if (favoriteStories.isNotEmpty) ...[
            const SizedBox(height: 24),
            const Text('Tus favoritos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.marronTexto)),
            const SizedBox(height: 12),
            ...favoriteStories.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: StoryCard(story: s, isFavorite: true, onTap: () async {
                    final startPage = await _library.getProgress(s.id);
                    if (!context.mounted) return;
                    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReaderScreen(story: s, initialPage: startPage)));
                    _load();
                  }),
                )),
          ],
          const SizedBox(height: 24),
          const Text('Cuentos para empezar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.marronTexto)),
          const SizedBox(height: 12),
          ...stories.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: StoryCard(story: s, isFavorite: _favorites.contains(s.id), onTap: () async {
                  final startPage = await _library.getProgress(s.id);
                  if (!context.mounted) return;
                  await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReaderScreen(story: s, initialPage: startPage)));
                  _load();
                }),
              )),
        ],
      ),
    );
  }
}
