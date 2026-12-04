import 'dart:math' as math;
import 'package:flutter/material.dart';

class BrushButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final IconData? icon;
  const BrushButton({super.key, required this.label, required this.onPressed, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: CustomPaint(
        painter: _BrushPainter(color: color, enabled: onPressed != null),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
            if (icon != null) ...[Icon(icon, color: Colors.white, size: 20), const SizedBox(width: 8)],
            Flexible(child: Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, shadows: [Shadow(color: Colors.black26, blurRadius: 2, offset: Offset(0,1))]))),
          ]),
        ),
      ),
    );
  }
}

class _BrushPainter extends CustomPainter {
  final Color color;
  final bool enabled;
  _BrushPainter({required this.color, required this.enabled});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = enabled ? color : color.withOpacity(0.45)..style = PaintingStyle.fill;
    final path = Path();
    final w = size.width, h = size.height;
    // irregular brushstroke blob
    path.moveTo(w * 0.03, h * 0.5);
    path.quadraticBezierTo(w * 0.02, h * 0.15, w * 0.18, h * 0.12);
    path.quadraticBezierTo(w * 0.35, h * 0.02, w * 0.55, h * 0.08);
    path.quadraticBezierTo(w * 0.78, h * 0.03, w * 0.92, h * 0.18);
    path.quadraticBezierTo(w * 0.99, h * 0.35, w * 0.97, h * 0.55);
    path.quadraticBezierTo(w * 0.98, h * 0.78, w * 0.85, h * 0.88);
    path.quadraticBezierTo(w * 0.65, h * 0.99, w * 0.42, h * 0.92);
    path.quadraticBezierTo(w * 0.2, h * 0.97, w * 0.08, h * 0.82);
    path.quadraticBezierTo(w * 0.01, h * 0.68, w * 0.03, h * 0.5);
    path.close();
    canvas.drawPath(path, paint);
    // brush texture strokes
    final strokePaint = Paint()..color = Colors.white.withOpacity(0.18)..strokeWidth = 2..style = PaintingStyle.stroke;
    for (int i = 0; i < 3; i++) {
      final y = h * (0.3 + i * 0.18);
      final p = Path();
      p.moveTo(w * 0.1, y);
      p.quadraticBezierTo(w * 0.4, y - 6, w * 0.9, y + 3);
      canvas.drawPath(p, strokePaint);
    }
  }
  @override
  bool shouldRepaint(covariant _BrushPainter old) => old.color != color || old.enabled != enabled;
}

class BrushColors {
  static const List<Color> palette = [
    Color(0xFFE8A87C), // peach pastel
    Color(0xFFB8D8BA), // mint green
    Color(0xFFA8C8E8), // soft blue
    Color(0xFFF4B8C1), // pink
    Color(0xFFD5B8E8), // lavender
    Color(0xFFF9D976), // butter yellow
    Color(0xFF9ED8D0), // teal pastel
  ];
  static Color at(int i) => palette[i % palette.length];
}
