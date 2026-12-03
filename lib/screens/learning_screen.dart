import 'package:flutter/material.dart';
import '../data/stories_data.dart';
import '../theme/app_theme.dart';
import '../widgets/story_card.dart';
import 'reader_screen.dart';

class LearningScreen extends StatelessWidget {
  const LearningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final educational = initialStories.where((s) => s.highlightLetter != null || s.id == 'osito').toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Aprendizaje')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Cuentos educativos para 3 a 7 años', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.marronTexto)),
          const SizedBox(height: 8),
          const Text('El aprendizaje se integra en la historia: letras, vocales, números, colores y emociones, sin convertir el cuento en una clase.',
              style: TextStyle(color: AppColors.marronSuave)),
          const SizedBox(height: 16),
          ...educational.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: StoryCard(story: s, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReaderScreen(story: s)))),
              )),
          const SizedBox(height: 16),
          const Text('Niveles por edad', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.marronTexto)),
          const SizedBox(height: 12),
          const Card(child: ListTile(leading: Icon(Icons.child_care, color: AppColors.dorado), title: Text('3-4 años'), subtitle: Text('Frases cortas, palabras sencillas, ilustraciones grandes y repetición.'))),
          const Card(child: ListTile(leading: Icon(Icons.school_outlined, color: AppColors.dorado), title: Text('5 años'), subtitle: Text('Historias breves, vocabulario progresivo, introducción a letras y números.'))),
          const Card(child: ListTile(leading: Icon(Icons.menu_book, color: AppColors.dorado), title: Text('6-7 años'), subtitle: Text('Historias más desarrolladas, vocabulario nuevo y pequeños retos de comprensión.'))),
          const SizedBox(height: 12),
          const Text('En los cuentos con letra objetivo, todas las apariciones de esa letra se resaltan automáticamente en el texto para ayudar al reconocimiento visual.',
              style: TextStyle(fontSize: 13, color: AppColors.marronSuave)),
        ],
      ),
    );
  }
}
