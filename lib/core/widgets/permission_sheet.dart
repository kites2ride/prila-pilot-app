import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// In-app explainer before sending the pilot to a system permission (Location, Notifications,
/// Display over other apps...). Lucide icon + type only; Allow / Cancel. Resolves to true on Allow.
class PermissionSheet extends StatelessWidget {
  const PermissionSheet({super.key, required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  static Future<bool> show(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String body,
  }) async {
    final allowed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => PermissionSheet(icon: icon, title: title, body: body),
    );
    return allowed == true;
  }

  /// Location, with Prila's wording.
  static Future<bool> location(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return show(
      context,
      icon: LucideIcons.mapPin,
      title: l10n.permLocationSheetTitle,
      body: l10n.permLocationSheetBody,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(icon, size: 28, color: colors.primary),
            const SizedBox(height: 14),
            Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: colors.primary)),
            const SizedBox(height: 8),
            Text(body, style: TextStyle(fontSize: 14.5, height: 1.45, color: colors.muted)),
            const SizedBox(height: 20),
            PrilaPrimaryButton(
              key: const Key('perm-allow'),
              label: l10n.permAllow,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: 6),
            TextButton(
              key: const Key('perm-cancel'),
              onPressed: () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48), foregroundColor: colors.secondary),
              child: Text(l10n.permCancel),
            ),
          ],
        ),
      ),
    );
  }
}
