import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/gita_themes.dart';

/// Atmospheric spiritual backdrop with soft radial aura and subtle
/// geometric sacred lotus rings painted cleanly at 60fps.
class AmbientCanvas extends StatelessWidget {
  const AmbientCanvas({
    super.key,
    required this.palette,
    required this.child,
    this.chapterSeed = 2,
  });

  final GitaPalette palette;
  final Widget child;
  final int chapterSeed;

  @override
  Widget build(BuildContext context) {
    final shift = ((chapterSeed % 6) - 2.5) * 0.12;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.bgTop, palette.bgMiddle, palette.bgBottom],
          stops: const [0.0, 0.52, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Soft ambient saffron / golden aura
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(shift, -0.35),
                  radius: 1.05,
                  colors: [
                    palette.auraColor.withValues(
                      alpha: palette.isDark ? 0.16 : 0.13,
                    ),
                    palette.auraColor.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          // Subtle bottom warm depth glow
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-shift, 0.85),
                  radius: 0.85,
                  colors: [
                    palette.accent.withValues(
                      alpha: palette.isDark ? 0.09 : 0.08,
                    ),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Delicate sacred mandala watermark
          IgnorePointer(
            child: CustomPaint(
              painter: _MandalaWatermarkPainter(
                color: palette.accent.withValues(
                  alpha: palette.isDark ? 0.045 : 0.055,
                ),
                rotation: chapterSeed * 0.18,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _MandalaWatermarkPainter extends CustomPainter {
  const _MandalaWatermarkPainter({
    required this.color,
    required this.rotation,
  });

  final Color color;
  final double rotation;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.44);
    final baseR = math.min(size.width, size.height) * 0.36;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);

    // Concentric rings
    canvas.drawCircle(Offset.zero, baseR, paint);
    canvas.drawCircle(Offset.zero, baseR * 0.72, paint);
    canvas.drawCircle(Offset.zero, baseR * 0.42, paint);

    // 12-petal sacred geometry arcs
    const petals = 12;
    for (var i = 0; i < petals; i++) {
      final angle = (2 * math.pi / petals) * i;
      final p1 = Offset(
        math.cos(angle) * baseR * 0.42,
        math.sin(angle) * baseR * 0.42,
      );
      final p2 = Offset(
        math.cos(angle) * baseR,
        math.sin(angle) * baseR,
      );
      canvas.drawLine(p1, p2, paint);

      final petalCenter = Offset(
        math.cos(angle) * baseR * 0.72,
        math.sin(angle) * baseR * 0.72,
      );
      canvas.drawCircle(petalCenter, baseR * 0.16, paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MandalaWatermarkPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.rotation != rotation;
  }
}
