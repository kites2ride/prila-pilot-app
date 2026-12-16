import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pilot/core/theme/prila_theme.dart';

class RadarSearchAnimation extends StatefulWidget {
  const RadarSearchAnimation({super.key, this.size = 180});
  final double size;

  @override
  State<RadarSearchAnimation> createState() => _RadarSearchAnimationState();
}

class _RadarSearchAnimationState extends State<RadarSearchAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          return CustomPaint(
            painter: _RadarPainter(progress: _c.value, color: colors.primary),
            child: Center(
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.primary,
                ),
                child: Icon(Icons.two_wheeler_rounded, color: colors.onPrimary),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({required this.progress, required this.color});
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width / 2;
    for (var i = 0; i < 3; i++) {
      final t = (progress + i / 3) % 1.0;
      final r = maxR * t;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color.withValues(alpha: (1 - t) * 0.45);
      canvas.drawCircle(center, r, paint);
    }
    // Flat rotating wedge (no gradient sweep).
    final sweep = Paint()
      ..style = PaintingStyle.fill
      ..color = color.withValues(alpha: 0.12);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: maxR * 0.95),
      progress * math.pi * 2,
      math.pi / 3,
      true,
      sweep,
    );
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
