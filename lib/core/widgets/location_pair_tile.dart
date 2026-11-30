import 'package:flutter/material.dart';
import 'package:pilot/core/theme/prila_colors.dart';
import 'package:pilot/core/theme/prila_theme.dart';

/// Pickup dot -> dashed line -> drop dot, with bold place names and muted labels.
class LocationPairTile extends StatelessWidget {
  const LocationPairTile({
    super.key,
    required this.pickup,
    required this.drop,
    this.pickupLabel = 'Pickup',
    this.dropLabel = 'Drop',
    this.pickupSubtitle,
    this.dropSubtitle,
  });

  final String pickup;
  final String drop;
  final String pickupLabel;
  final String dropLabel;
  final String? pickupSubtitle;
  final String? dropSubtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              const SizedBox(height: 4),
              _Dot(color: colors.pickup),
              Expanded(child: CustomPaint(size: const Size(2, double.infinity), painter: _DashPainter(colors.border))),
              _Dot(color: colors.drop),
              const SizedBox(height: 4),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Place(label: pickupLabel, name: pickup, subtitle: pickupSubtitle, colors: colors),
                const SizedBox(height: 14),
                _Place(label: dropLabel, name: drop, subtitle: dropSubtitle, colors: colors),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Place extends StatelessWidget {
  const _Place({required this.label, required this.name, required this.colors, this.subtitle});
  final String label;
  final String name;
  final String? subtitle;
  final PrilaColors colors;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: colors.muted)),
        const SizedBox(height: 2),
        Text(
          name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: colors.primary, height: 1.25),
        ),
        if (subtitle != null && subtitle!.isNotEmpty && subtitle != name)
          Text(
            subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: colors.muted),
          ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
  }
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    const dash = 4.0;
    const gap = 3.0;
    var y = 4.0;
    while (y < size.height - 4) {
      canvas.drawLine(Offset(size.width / 2, y), Offset(size.width / 2, (y + dash).clamp(0, size.height - 4)), paint);
      y += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}
