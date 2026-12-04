import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/story.dart';
import '../theme/app_theme.dart';
import 'animated_illustration.dart';

// Ilustración con animación ambiental suave y lenta - Etapa 7
class StoryIllustration extends StatefulWidget {
  final Story story;
  final StoryPage page;
  final double? height;
  const StoryIllustration({super.key, required this.story, required this.page, this.height});
  @override
  State<StoryIllustration> createState() => _StoryIllustrationState();
}

class _StoryIllustrationState extends State<StoryIllustration> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  Color _bg() {
    switch (widget.story.colorSeed) {
      case ColorSeed.conejo: return AppColors.verdeMenta;
      case ColorSeed.mariposas: return AppColors.rosa;
      case ColorSeed.globos: return AppColors.celeste;
      case ColorSeed.zorrito: return AppColors.amarilloMantequilla;
      case ColorSeed.tortuga: return AppColors.lavanda;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.page.assetImagePath != null) {
      if (widget.story.id == 'ardilla-semilla-magica') {
        return AnimatedStoryIllustration(assetPath: widget.page.assetImagePath!, height: widget.height);
      }
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(
          widget.page.assetImagePath!,
          height: widget.height,
          fit: BoxFit.cover,
          width: double.infinity,
          errorBuilder: (context, error, stack) => const Center(child: Text('🌳', style: TextStyle(fontSize: 72))),
        ),
      );
    }
    if (widget.page.customImagePath != null && File(widget.page.customImagePath!).existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.file(File(widget.page.customImagePath!), height: widget.height, fit: BoxFit.cover, width: double.infinity),
      );
    }
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_bg(), AppColors.papel]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final dy = math.sin(_controller.value * 2 * math.pi) * 6;
          return Transform.translate(offset: Offset(0, dy), child: child);
        },
        child: Center(child: Text(widget.page.sceneEmoji, style: const TextStyle(fontSize: 72))),
      ),
    );
  }
}
