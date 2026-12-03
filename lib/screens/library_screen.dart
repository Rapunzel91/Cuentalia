import 'package:flutter/material.dart';
import '../data/stories_data.dart';
import '../models/story.dart';
import '../services/custom_stories_service.dart';
import '../services/library_service.dart';
import '../theme/app_theme.dart';
import '../widgets/story_card.dart';
import 'reader_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _service = LibraryService();
  String _category = 'Todas';
  String _query = '';
  Set<String> _favorites = {};
  List<Story> _customStories = [];
  final List<String> _categories = ['Todas', 'Favoritos', 'Amistad', 'Aprendizaje', 'Valores', 'Emociones', 'Aventuras', 'Animales', 'Fantasía', 'Para dormir'];

  @override
  void initState() { super.initState(); _loadFavorites(); }

  Future<void> _loadFavorites() async {
    final favs = await _service.getFavorites();
    final custom = await CustomStoriesService().loadCustomStories();
    if (mounted) setState(() { _favorites = favs; _customStories = custom; });
  }

  Future<void> _toggleFavorite(String storyId) async {
    await _service.toggleFavorite(storyId);
    await _loadFavorites();
  }

  List<Story> get _filtered {
    var list = [...initialStories, ..._customStories];
    if (_category == 'Favoritos') {
      list = list.where((s) => _favorites.contains(s.id)).toList();
    } else if (_category != 'Todas') {
      list = list.where((s) => s.category == _category).toList();
    }
    if (_query.trim().isNotEmpty) {
      final q = _query.toLowerCase();
      list = list.where((s) => s.title.toLowerCase().contains(q) || s.description.toLowerCase().contains(q)).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Biblioteca de cuentos')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: TextField(
            decoration: const InputDecoration(labelText: 'Buscar cuento', prefixIcon: Icon(Icons.search), border: OutlineInputBorder()),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: _categories.map((c) {
              final selected = c == _category;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(label: Text(c), selected: selected, selectedColor: AppColors.amarilloMantequilla, onSelected: (_) => setState(() => _category = c)),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: _filtered.isEmpty
              ? const Center(child: Text('No hay cuentos aquí todavía.'))
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.82),
                  itemCount: _filtered.length,
                  itemBuilder: (context, i) {
                    final story = _filtered[i];
                    return StoryCard(
                      story: story,
                      isFavorite: _favorites.contains(story.id),
                      onToggleFavorite: () => _toggleFavorite(story.id),
                      onTap: () async {
                        final startPage = await _service.getProgress(story.id);
                        if (!context.mounted) return;
                        await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReaderScreen(story: story, initialPage: startPage)));
                        _loadFavorites();
                      },
                    );
                  },
                ),
        ),
      ]),
    );
  }
}
