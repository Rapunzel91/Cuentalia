import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'adults_area_screen.dart';

// Control parental: operación sencilla que un niño pequeño no resuelve fácilmente.
class ParentalGateScreen extends StatefulWidget {
  const ParentalGateScreen({super.key});
  @override
  State<ParentalGateScreen> createState() => _ParentalGateScreenState();
}

class _ParentalGateScreenState extends State<ParentalGateScreen> {
  final _rand = Random();
  late int _a;
  late int _b;
  late List<int> _options;
  String? _error;

  @override
  void initState() { super.initState(); _newQuestion(); }

  void _newQuestion() {
    _a = 4 + _rand.nextInt(9);
    _b = 3 + _rand.nextInt(9);
    final correct = _a + _b;
    final options = <int>{correct, correct + 1 + _rand.nextInt(3), correct - 1 - _rand.nextInt(2)};
    while (options.length < 3) { options.add(correct + 2 + _rand.nextInt(5)); }
    _options = options.toList()..shuffle(_rand);
    _error = null;
  }

  void _answer(int value) {
    if (value == _a + _b) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const AdultsAreaScreen()));
    } else {
      setState(() { _error = 'Esa no es. Intenta de nuevo.'; _newQuestion(); });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Área de adultos')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('Esta sección es solo para adultos.', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.marronTexto)),
          const SizedBox(height: 8),
          const Text('Resuelve esta operación para continuar:', style: TextStyle(color: AppColors.marronSuave)),
          const SizedBox(height: 24),
          Text('¿Cuánto es $_a + $_b ?', textAlign: TextAlign.center, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.marronTexto)),
          const SizedBox(height: 24),
          ..._options.map((o) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ElevatedButton(onPressed: () => _answer(o), child: Text('$o')),
              )),
          if (_error != null) Text(_error!, style: const TextStyle(color: Colors.redAccent)),
          const Spacer(),
          const Text('Cuentalia no tiene chat, redes sociales ni enlaces externos. El micrófono solo se usa cuando un adulto inicia una grabación, y las grabaciones se guardan privadas en este dispositivo.',
              style: TextStyle(fontSize: 12, color: AppColors.marronSuave)),
        ]),
      ),
    );
  }
}
