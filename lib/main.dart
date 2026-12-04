// Cuentalia - Punto de entrada
// Etapas 2 y 3: identidad visual, navegación y libro abierto en horizontal.
import 'package:flutter/material.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const CuentaliaApp());
}

class CuentaliaApp extends StatelessWidget {
  const CuentaliaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cuentalia',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const WelcomeScreen(),
    );
  }
}
