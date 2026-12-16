import 'package:flutter/material.dart';
import 'package:pilot/core/theme/prila_theme.dart';

/// Flat round icon at the top of the full-screen gates (maintenance, update).
class GateIcon extends StatelessWidget {
  const GateIcon(this.icon, {super.key});
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(shape: BoxShape.circle, color: colors.subtle),
      child: Icon(icon, size: 32, color: colors.primary),
    );
  }
}
