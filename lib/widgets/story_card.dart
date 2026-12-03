import 'package:flutter/material.dart';
import '../models/story.dart';
import '../theme/app_theme.dart';
import 'story_illustration.dart';

class StoryCard extends StatelessWidget {
  final Story story;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;
  const StoryCard({super.key, required this.story, required this.onTap, this.isFavorite = false, this.onToggleFavorite});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 120, child: StoryIllustration(story: story, page: story.pages.first)),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(story.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.marronTexto))),
                  if (onToggleFavorite != null)
                    IconButton(
                      icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: isFavorite ? Colors.redAccent : AppColors.marronSuave),
                      tooltip: isFavorite ? 'Quitar de favoritos' : 'Agregar a favoritos',
                      onPressed: onToggleFavorite,
                      visualDensity: VisualDensity.compact,
                    ),
                ]),
                const SizedBox(height: 4),
                Text('${story.category} · ${story.ageMin}-${story.ageMax} años · ${story.pageCount} páginas', style: const TextStyle(fontSize: 12, color: AppColors.marronSuave)),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
