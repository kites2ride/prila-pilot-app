import 'package:flutter/material.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// Flat status pill used by the checklist hub and the verification tracker.
class DocPill extends StatelessWidget {
  const DocPill({super.key, required this.state, this.optional = false});

  /// pending | uploaded | in_review | approved | action_needed
  final String state;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    const amber = Color(0xFFB45309);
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
