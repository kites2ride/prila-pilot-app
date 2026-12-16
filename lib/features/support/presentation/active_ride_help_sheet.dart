import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pilot/core/support/support_config.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/auth/presentation/login_help_sheet.dart' show UriLauncher;
import 'package:pilot/features/support/presentation/support_contact_buttons.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// Compact live-trip help (SOS / Safety): three big actions, no articles. Reached only via `HelpRouter`.
class ActiveRideHelpSheet extends ConsumerWidget {
  const ActiveRideHelpSheet({super.key, this.onCustomerUnreachable, this.launch = SupportContactButtons.defaultLaunch});

  /// Runs the trip screen's existing cancel flow ("Rider not reachable"). Null when the trip can't be cancelled.
  final VoidCallback? onCustomerUnreachable;
  final UriLauncher launch;

  static Future<void> show(
    BuildContext context, {
    VoidCallback? onCustomerUnreachable,
    UriLauncher? launch,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => ActiveRideHelpSheet(
      onCustomerUnreachable: onCustomerUnreachable,
      launch: launch ?? SupportContactButtons.defaultLaunch,
    ),
  );

  Future<void> _dial(BuildContext context, String number, String failMessage) async {
    final messenger = ScaffoldMessenger.of(context);
    final digits = number.replaceAll(RegExp(r'[^\d+]'), '');
    final ok = digits.isNotEmpty && await launch(Uri(scheme: 'tel', path: digits));
    if (!ok) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failMessage)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final helpline = ref.watch(supportConfigProvider).phone;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.activeHelpTitle,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: colors.primary),
            ),
            const SizedBox(height: 12),
            if (onCustomerUnreachable != null)
              _Action(
                key: const Key('active-help-unreachable'),
                icon: LucideIcons.userX,
                title: l10n.activeHelpCustomerUnreachable,
                body: l10n.activeHelpCustomerUnreachableBody,
                onTap: () {
                  Navigator.of(context).pop();
                  onCustomerUnreachable!();
                },
              ),
            _Action(
              key: const Key('active-help-helpline'),
              icon: LucideIcons.headset,
              title: l10n.callHelpline,
              body: l10n.activeHelpHelplineBody,
              onTap: () => _dial(context, helpline, l10n.supportCallUnavailable),
            ),
            _Action(
              key: const Key('active-help-emergency'),
              icon: LucideIcons.siren,
              title: l10n.emergency112,
              body: l10n.emergency112Body,
              danger: true,
              onTap: () => _dial(context, '112', l10n.callFailed),
            ),
          ],
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    final accent = danger ? colors.danger : colors.primary;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: danger ? colors.danger : colors.border),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: colors.surface,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(icon, size: 22, color: accent),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: accent)),
                        const SizedBox(height: 2),
                        Text(body, style: TextStyle(fontSize: 13, height: 1.35, color: colors.muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
