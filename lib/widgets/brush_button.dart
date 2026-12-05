import 'package:flutter/material.dart';

class BrushButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final IconData? icon;
  const BrushButton({super.key, required this.label, required this.onPressed, required this.color, this.icon});

  String? get _asset {
    final map = {
      const Color(0xFFF48FB1): 'assets/images/brush_pink.png',
      const Color(0xFFE91E63): 'assets/images/brush_magenta.png',
      const Color(0xFF4DD0C7): 'assets/images/brush_teal.png',
      const Color(0xFFFFD54F): 'assets/images/brush_yellow.png',
      const Color(0xFFBA94E9): 'assets/images/brush_lavender.png',
      const Color(0xFFFFAB91): 'assets/images/brush_peach.png',
      const Color(0xFF81D4A0): 'assets/images/brush_mint.png',
    };
    return map[color];
  }

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final asset = _asset;
    return GestureDetector(
      onTap: onPressed,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.45,
        child: SizedBox(
          width: 300,
          height: 76,
          child: Stack(alignment: Alignment.center, children: [
            if (asset != null)
              Positioned.fill(child: Image.asset(asset, fit: BoxFit.fill))
            else
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(18)),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                if (icon != null) ...[Icon(icon, color: Colors.white, size: 20), const SizedBox(width: 8)],
                Flexible(child: Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold, shadows: [Shadow(color: Colors.white38, blurRadius: 2, offset: Offset(0, 1))]))),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class BrushColors {
  static const List<Color> palette = [
    Color(0xFFF48FB1), // rosa pincelada
    Color(0xFF4DD0C7), // turquesa pincelada
    Color(0xFFFFD54F), // amarillo pincelada
    Color(0xFFE91E63), // magenta pincelada
    Color(0xFFBA94E9), // lavanda pincelada
    Color(0xFFFFAB91), // durazno pincelada
    Color(0xFF81D4A0), // menta pincelada
  ];
  static Color at(int i) => palette[i % palette.length];
}
