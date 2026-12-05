import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../models/story.dart';
import '../theme/app_theme.dart';

// Ilustración completa que ocupa toda la hoja sin recortarse:
// fondo difuminado (la misma imagen ampliada) + imagen completa al frente,
// grande y centrada. Así la hoja se ve llena, sin márgenes vacíos ni recortes.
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

  Widget _fullBleed(String assetPath) {
    return Stack(fit: StackFit.expand, children: [
      // Fondo: misma imagen ampliada y difuminada para llenar la hoja
      ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: 28, sigmaY: 28),
        child: Opacity(
          opacity: 0.75,
          child: Image.asset(assetPath, fit: BoxFit.cover, width: double.infinity, height: double.infinity),
        ),
      ),
      // Frente: imagen completa, grande, sin recorte
      Image.asset(
        assetPath,
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
        alignment: Alignment.center,
        errorBuilder: (context, error, stack) => const Center(child: Text('🌳', style: TextStyle(fontSize: 72))),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    if (page.assetImagePath != null) {
      return Container(color: AppColors.papel, child: _fullBleed(page.assetImagePath!));
    }
    if (page.customImagePath != null && File(page.customImagePath!).existsSync()) {
      return Container(
        color: AppColors.papel,
        child: Stack(fit: StackFit.expand, children: [
          ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 28, sigmaY: 28),
            child: Opacity(opacity: 0.75, child: Image.file(File(page.customImagePath!), fit: BoxFit.cover, width: double.infinity, height: double.infinity)),
          ),
          Image.file(File(page.customImagePath!), fit: BoxFit.contain, width: double.infinity, height: double.infinity, alignment: Alignment.center),
        ]),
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
