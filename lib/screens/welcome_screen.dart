import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/brush_button.dart';
import 'main_menu_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.crema, AppColors.rosa, AppColors.celeste, AppColors.verdeMenta]))),
        BackdropFilter(filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18), child: Container(color: Colors.white.withOpacity(0.25))),
        Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
          // Portada destacada en marco decorativo (sin emojis)
          Container(
            width: 180,
            height: 240,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 18, offset: Offset(0, 8))],
              border: Border.all(color: AppColors.dorado, width: 3),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: Image.asset(
                'assets/illustrations/la_pequena_ardilla_y_la_semilla_magica/cover.jpg',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) => Container(color: AppColors.verdeMenta, child: const Icon(Icons.auto_stories, size: 64, color: AppColors.marronTexto)),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text('Cuentalia', style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: AppColors.marronTexto)),
          const SizedBox(height: 8),
          const Text('Cuentos que cobran vida con tu voz', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: AppColors.marronSuave)),
          const SizedBox(height: 28),
          BrushButton(label: '¿Leemos un cuento?', color: BrushColors.at(0), onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MainMenuScreen()))),
        ]))),
      ]),
    );
  }
}
