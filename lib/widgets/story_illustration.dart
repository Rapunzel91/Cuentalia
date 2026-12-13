import 'dart:io';
import 'package:flutter/material.dart';
import '../models/story.dart';
import '../theme/app_theme.dart';
import 'video_illustration.dart';

// Ilustración que ocupa toda la hoja sin recortarse ni bordes borrosos:
// las imágenes están en formato horizontal (1.5:1) igual que la hoja del libro,
// así que llenan la página completa con BoxFit.cover sin perder nada.
class StoryIllustration extends StatelessWidget {
  final Story story;
  final StoryPage page;
  final double? height;
  const StoryIllustration({super.key, required this.story, required this.page, this.height});

  Color _bg() {
    switch (story.colorSeed) {
      case ColorSeed.conejo: return AppColors.verdeMenta;
      case ColorSeed.mariposas: return AppColors.rosa;
      case ColorSeed.globos: return AppColors.celeste;
      case ColorSeed.zorrito: return AppColors.amarilloMantequilla;
      case ColorSeed.tortuga: return AppColors.lavanda;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (page.assetImagePath != null) {
      // Prueba: páginas 1 y 2 de la ardilla usan los videos que mandó Sofia en loop,
      // con la imagen estática como respaldo si el video no carga.
      // Los videos ya vienen recortados (sin el primer segundo).
      if (story.id == 'ardilla-semilla-magica' && page.assetImagePath!.endsWith('page1.jpg')) {
        return VideoIllustration(key: ValueKey(page.assetImagePath), videoAsset: 'assets/animations/ardilla_page1.mp4', fallbackAsset: page.assetImagePath!, height: height);
      }
      if (story.id == 'ardilla-semilla-magica' && page.assetImagePath!.endsWith('page2.jpg')) {
        return VideoIllustration(key: ValueKey(page.assetImagePath), videoAsset: 'assets/animations/ardilla_page2.mp4', fallbackAsset: page.assetImagePath!, height: height);
      }
      if (story.id == 'ardilla-semilla-magica' && page.assetImagePath!.endsWith('page3.jpg')) {
        return VideoIllustration(key: ValueKey(page.assetImagePath), videoAsset: 'assets/animations/ardilla_page3.mp4', fallbackAsset: page.assetImagePath!, height: height);
      }
      if (story.id == 'ardilla-semilla-magica' && page.assetImagePath!.endsWith('page4.jpg')) {
        return VideoIllustration(key: ValueKey(page.assetImagePath), videoAsset: 'assets/animations/ardilla_page4.mp4', fallbackAsset: page.assetImagePath!, height: height);
      }
      if (story.id == 'ardilla-semilla-magica' && page.assetImagePath!.endsWith('page5.jpg')) {
        return VideoIllustration(key: ValueKey(page.assetImagePath), videoAsset: 'assets/animations/ardilla_page5.mp4', fallbackAsset: page.assetImagePath!, height: height);
      }
      if (story.id == 'ardilla-semilla-magica' && page.assetImagePath!.endsWith('page6.jpg')) {
        return VideoIllustration(key: ValueKey(page.assetImagePath), videoAsset: 'assets/animations/ardilla_page6.mp4', fallbackAsset: page.assetImagePath!, height: height);
      }
      return Image.asset(
        page.assetImagePath!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        alignment: Alignment.center,
        errorBuilder: (context, error, stack) => Center(child: Text(page.sceneEmoji, style: const TextStyle(fontSize: 72))),
      );
    }
    if (page.customImagePath != null && File(page.customImagePath!).existsSync()) {
      return Image.file(
        File(page.customImagePath!),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        alignment: Alignment.center,
      );
    }
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_bg(), AppColors.papel]),
      ),
      child: Center(child: Text(page.sceneEmoji, style: const TextStyle(fontSize: 72))),
    );
  }
}
