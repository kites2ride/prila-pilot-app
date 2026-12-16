import 'package:flutter/material.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// Leading icon for a document row, matching [DocPill]: a green tick only when the document is really approved.
(IconData, Color?) docStateIcon(BuildContext context, String state) {
  final colors = context.prilaColors;
  return switch (state) {
    'approved' => (Icons.check_circle, colors.pickup),
    'action_needed' => (Icons.error_outline, colors.danger),
    'in_review' => (Icons.schedule, DocPill.amberOf(context)),
    'uploaded' => (Icons.cloud_done_outlined, colors.pickup),
    _ => (Icons.upload_file_outlined, null),
  };
}

/// Flat status pill used by the checklist hub and the verification tracker.
class DocPill extends StatelessWidget {
  const DocPill({super.key, required this.state, this.optional = false});

  /// pending | uploaded | in_review | approved | action_needed
  final String state;
  final bool optional;

  static const _amberLight = Color(0xFFB45309);
  static const _amberDark = Color(0xFFF59E0B);

  /// Amber that stays readable on both themes (the light-mode amber is too dim on near-black).
  static Color amberOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? _amberDark : _amberLight;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final amber = DocPill.amberOf(context);
    final (String label, Color color) = switch (state) {
      'approved' => (l10n.obPillApproved, colors.pickup),
      'action_needed' => (l10n.obPillAction, colors.danger),
      'in_review' => (l10n.obPillInReview, amber),
      'uploaded' => (l10n.obPillSaved, colors.pickup),
      _ => (optional ? l10n.obOptional : l10n.obPillPending, colors.muted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }
}
