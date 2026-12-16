import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// "Use Maps inside the Prila Pilot App": three Lucide-icon points, a privacy line and I Agree.
/// Type and icons only: no image, illustration or emoji. Resolves to true when the pilot agrees.
class MapsConsentSheet extends StatelessWidget {
  const MapsConsentSheet({super.key});

  static Future<bool> show(BuildContext context) async {
    final agreed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const MapsConsentSheet(),
    );
    return agreed == true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final points = [
      (LucideIcons.navigation, l10n.mapsConsentPoint1),
      (LucideIcons.mapPin, l10n.mapsConsentPoint2),
      (LucideIcons.shieldCheck, l10n.mapsConsentPoint3),
    ];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.mapsConsentTitle,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, height: 1.25, color: colors.primary),
            ),
            const SizedBox(height: 16),
            for (final p in points)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(p.$1, size: 20, color: colors.primary),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(p.$2, style: TextStyle(fontSize: 14.5, height: 1.4, color: colors.primary)),
                    ),
                  ],
                ),
              ),
            Text(l10n.mapsConsentPrivacy, style: TextStyle(fontSize: 12.5, height: 1.45, color: colors.muted)),
            const SizedBox(height: 18),
            PrilaPrimaryButton(
              key: const Key('maps-agree'),
              label: l10n.mapsConsentAgree,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: 6),
            TextButton(
              key: const Key('maps-not-now'),
              onPressed: () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48), foregroundColor: colors.secondary),
              child: Text(l10n.notNow),
            ),
          ],
        ),
      ),
    );
  }
}
