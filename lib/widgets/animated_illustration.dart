import 'dart:math' as math;
import 'package:flutter/material.dart';

// Animaciones suaves en loop para "La pequeña ardilla y la semilla mágica"
// Todas orgánicas, naturales, nunca se quedan inmóviles.

int _pageNumber(String? assetPath) {
  if (assetPath == null) return 0;
  final m = RegExp(r'page(\d+)\.jpg').firstMatch(assetPath);
  if (m == null) return 0;
  return int.tryParse(m.group(1)!) ?? 0;
}

class AnimatedStoryIllustration extends StatefulWidget {
  final String assetPath;
  final double? height;
  const AnimatedStoryIllustration({super.key, required this.assetPath, this.height});

  @override
  State<AnimatedStoryIllustration> createState() => _AnimatedStoryIllustrationState();
}

class _AnimatedStoryIllustrationState extends State<AnimatedStoryIllustration> with TickerProviderStateMixin {
  late final AnimationController _sway; // vegetación / respiración suave
  late final AnimationController _bounce; // brincos
  late final AnimationController _wiggle; // colita / orejitas
  late final AnimationController _drops; // agua
  late final AnimationController _sparkle; // destellos flor
  late final AnimationController _insects; // insectos volando

  @override
  void initState() {
    super.initState();
    _sway = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat(reverse: true);
    _bounce = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);
    _wiggle = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
    _drops = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
    _sparkle = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
    _insects = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
  }

  @override
  void dispose() {
    _sway.dispose();
    _bounce.dispose();
    _wiggle.dispose();
    _drops.dispose();
    _sparkle.dispose();
    _insects.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final page = _pageNumber(widget.assetPath);
    final bool hasWater = page == 4 || page == 6;
    final bool hasSparkle = page == 8;
    final bool hasInsects = page == 9 || page == 10;
    final bool jumping = page == 7 || page == 10;
    final bool wiggle = page == 5 || page == 6 || page == 8 || page == 9;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Imagen base con movimiento orgánico suave
          AnimatedBuilder(
            animation: Listenable.merge([_sway, _bounce, _wiggle]),
            builder: (context, child) {
              final t = _sway.value * 2 * math.pi;
              double dy = math.sin(t) * 3; // respiración / vegetación
              double dx = math.sin(t * 0.7) * 2;
              double rot = math.sin(t * 0.5) * 0.008; // balanceo de hojas
              double scale = 1.0 + math.sin(t * 0.8) * 0.006;

              if (jumping) {
                final bt = _bounce.value * 2 * math.pi;
                dy -= (math.sin(bt).abs()) * 10; // brincos suaves
              }
              if (page == 2) {
                // eleva suavemente la semilla: sube y baja
                dy -= (math.sin(t) * 0.5 + 0.5) * 5;
              }
              if (wiggle) {
                final wt = _wiggle.value * 2 * math.pi;
                rot += math.sin(wt) * 0.012; // colita / orejitas
                dx += math.sin(wt) * 1.5;
              }
              if (page == 1) {
                // olfateo suave: pequeño vaivén adelante/atrás
                dx += math.sin(t * 1.4) * 2.5;
              }

              return Transform.translate(
                offset: Offset(dx, dy),
                child: Transform.rotate(
                  angle: rot,
                  child: Transform.scale(scale: scale, child: child),
                ),
              );
            },
            child: Image.asset(
              widget.assetPath,
              height: widget.height,
              fit: BoxFit.cover,
              width: double.infinity,
              errorBuilder: (context, error, stack) => const Center(child: Text('🌳', style: TextStyle(fontSize: 72))),
            ),
          ),

          // Gotas de agua (páginas 4 y 6)
          if (hasWater)
            AnimatedBuilder(
              animation: _drops,
              builder: (context, child) {
                return CustomPaint(
                  painter: _WaterPainter(progress: _drops.value),
                  size: Size.infinite,
                );
              },
            ),

          // Destellos de la flor (página 8)
          if (hasSparkle)
            AnimatedBuilder(
              animation: _sparkle,
              builder: (context, child) {
                return CustomPaint(
                  painter: _SparklePainter(progress: _sparkle.value),
                  size: Size.infinite,
                );
              },
            ),

          // Insectos volando (páginas 9 y 10)
          if (hasInsects)
            AnimatedBuilder(
              animation: _insects,
              builder: (context, child) {
                return CustomPaint(
                  painter: _InsectPainter(progress: _insects.value),
                  size: Size.infinite,
                );
              },
            ),
        ],
      ),
    );
  }
}

class _WaterPainter extends CustomPainter {
  final double progress;
  _WaterPainter({required this.progress});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.lightBlueAccent.withOpacity(0.75)..style = PaintingStyle.fill;
    final cx = size.width * 0.52;
    final startY = size.height * 0.42;
    for (int i = 0; i < 5; i++) {
      final p = (progress + i * 0.2) % 1.0;
      final y = startY + p * size.height * 0.28;
      final x = cx + math.sin(p * 6 + i) * 4;
      final r = 2.2 + (1 - p) * 1.5;
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }
  @override
  bool shouldRepaint(covariant _WaterPainter old) => old.progress != progress;
}

class _SparklePainter extends CustomPainter {
  final double progress;
  _SparklePainter({required this.progress});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.amberAccent.withOpacity(0.85)..style = PaintingStyle.fill;
    final cx = size.width * 0.5;
    final cy = size.height * 0.38;
    for (int i = 0; i < 6; i++) {
      final angle = i * math.pi / 3 + progress * 0.6;
      final dist = 28 + math.sin(progress * 2 * math.pi + i) * 10;
      final x = cx + math.cos(angle) * dist;
      final y = cy + math.sin(angle) * dist * 0.7;
      final s = 2 + math.sin(progress * 4 * math.pi + i * 2).abs() * 2.5;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      final path = Path()
        ..moveTo(0, -s * 2)
        ..lineTo(s * 0.6, -s * 0.6)
        ..lineTo(s * 2, 0)
        ..lineTo(s * 0.6, s * 0.6)
        ..lineTo(0, s * 2)
        ..lineTo(-s * 0.6, s * 0.6)
        ..lineTo(-s * 2, 0)
        ..lineTo(-s * 0.6, -s * 0.6)
        ..close();
      canvas.drawPath(path, paint);
      canvas.restore();
    }
  }
  @override
  bool shouldRepaint(covariant _SparklePainter old) => old.progress != progress;
}

class _InsectPainter extends CustomPainter {
  final double progress;
  _InsectPainter({required this.progress});
  @override
  void paint(Canvas canvas, Size size) {
    void drawBee(double cx, double cy, double angle) {
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(angle);
      final body = Paint()..color = Colors.amber.shade600;
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 10, height: 7), body);
      final wing = Paint()..color = Colors.white.withOpacity(0.8);
      canvas.drawOval(Rect.fromCenter(center: const Offset(-2, -4), width: 7, height: 4), wing);
      canvas.drawOval(Rect.fromCenter(center: const Offset(2, -4), width: 7, height: 4), wing);
      canvas.restore();
    }
    void drawButterfly(double cx, double cy, double angle) {
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(angle);
      final paint = Paint()..color = Colors.purple.shade300.withOpacity(0.85);
      canvas.drawOval(Rect.fromCenter(center: const Offset(-4, -3), width: 8, height: 6), paint);
      canvas.drawOval(Rect.fromCenter(center: const Offset(4, -3), width: 8, height: 6), paint);
      canvas.drawOval(Rect.fromCenter(center: const Offset(-4, 3), width: 7, height: 5), paint);
      canvas.drawOval(Rect.fromCenter(center: const Offset(4, 3), width: 7, height: 5), paint);
      canvas.restore();
    }
    final cx = size.width * 0.5;
    final cy = size.height * 0.42;
    for (int i = 0; i < 3; i++) {
      final a = progress * 2 * math.pi + i * 2.1;
      final r = 55 + i * 18;
      final x = cx + math.cos(a) * r;
      final y = cy + math.sin(a) * r * 0.55;
      if (i == 1) {
        drawButterfly(x, y, a + math.pi / 2);
      } else {
        drawBee(x, y, a + math.pi / 2);
      }
    }
  }
  @override
  bool shouldRepaint(covariant _InsectPainter old) => old.progress != progress;
}
