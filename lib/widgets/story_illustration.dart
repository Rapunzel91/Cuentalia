import 'dart:io';
import 'package:flutter/material.dart';
import '../models/story.dart';
import '../theme/app_theme.dart';

// Ilustración completa, sin recortes: la imagen se muestra entera
// (BoxFit.contain) sobre fondo color papel. Sin animaciones por ahora.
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
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          color: AppColors.papel,
          child: Image.asset(
            page.assetImagePath!,
            height: height,
            fit: BoxFit.contain,
            width: double.infinity,
            errorBuilder: (context, error, stack) => const Center(child: Text('🌳', style: TextStyle(fontSize: 72))),
          ),
        ),
      );
    }
    if (page.customImagePath != null && File(page.customImagePath!).existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          color: AppColors.papel,
          child: Image.file(File(page.customImagePath!), height: height, fit: BoxFit.contain, width: double.infinity),
        ),
      );
    }
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_bg(), AppColors.papel]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(child: Text(page.sceneEmoji, style: const TextStyle(fontSize: 72))),
    );
  }
}
