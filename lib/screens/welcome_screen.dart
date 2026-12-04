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
          const Text('📖', style: TextStyle(fontSize: 72)),
          const SizedBox(height: 12),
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
