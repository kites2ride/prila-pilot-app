import 'package:flutter/material.dart';

/// Purple "PILOT" pill with speed wings, from the Prila Pilot app icon.
/// Pilot app only (asset is not bundled in the customer app).
class PrilaPilotBadge extends StatelessWidget {
  const PrilaPilotBadge({super.key, this.height = 20});

  static const asset = 'assets/brand/prila-pilot-badge.png';

  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
  }
}
