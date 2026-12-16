import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pilot/core/support/support_config.dart';
import 'package:pilot/features/account/domain/pilot_profile_view.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/l10n/app_localizations.dart';
import 'package:pilot/features/support/application/help_router.dart';
import 'package:pilot/features/support/domain/help_context.dart';
import 'package:pilot/features/support/presentation/support_contact_buttons.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a [Uri]; returns whether it launched. Injectable so tests can verify the support actions.
typedef UriLauncher = Future<bool> Function(Uri uri);

Future<bool> _defaultLaunch(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}

/// WhatsApp wants digits only with a country code; bare 10-digit Indian numbers get +91.
String whatsappDigits(String phone) {
  final d = phone.replaceAll(RegExp(r'\D'), '');
  return d.length == 10 ? '91$d' : d;
}

/// Pre-login support sheet: common sign-in answers plus Call / WhatsApp support.
class LoginHelpSheet extends ConsumerWidget {
  const LoginHelpSheet({super.key, this.launch = _defaultLaunch});

  final UriLauncher launch;

  static Future<void> show(BuildContext context, {UriLauncher? launch}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => LoginHelpSheet(launch: launch ?? _defaultLaunch),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final cfg = ref.watch(supportConfigProvider);
    final phone = cfg.phone;
    final hasPhone = phone.trim().isNotEmpty;
    final hours = cfg.hoursFor(Localizations.localeOf(context));

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.loginHelpTitle,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 12),
            _HelpItem(
              icon: CupertinoIcons.chat_bubble_text,
              title: l10n.helpNoOtpTitle,
              body: l10n.helpNoOtpBody,
            ),
            _HelpItem(
              icon: CupertinoIcons.phone_arrow_right,
              title: l10n.helpChangedNumberTitle,
              body: l10n.helpChangedNumberBody,
            ),
            _HelpItem(
              icon: CupertinoIcons.doc_text,
              title: l10n.helpNewPilotTitle,
              body: l10n.helpNewPilotBody,
            ),
            if (hasPhone || hours.isNotEmpty)
            Container(
              key: const Key('help-contact-info'),
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasPhone) ...[
                    Text(
                      l10n.supportHelpline,
                      style: TextStyle(fontSize: 12, color: colors.muted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatPilotPhone(phone),
                      key: const Key('help-number'),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: colors.primary,
                      ),
                    ),
                  ],
                  if (hours.isNotEmpty) ...[
                    if (hasPhone) const SizedBox(height: 6),
                    Text(
                      l10n.supportHoursLine(hours),
                      key: const Key('help-hours'),
                      style: TextStyle(fontSize: 13, color: colors.muted),
                    ),
                  ],
                ],
              ),
            ),
            TextButton(
              key: const Key('help-more-topics'),
              onPressed: () {
                final nav = Navigator.of(context);
                nav.pop();
                HelpRouter.openOn(nav, nav.context, const HelpContext.general(), launch: launch);
              },
              child: Text(l10n.moreHelpTopics),
            ),
            const SizedBox(height: 4),
            SupportContactButtons(helpContext: const HelpContext.preLogin(), launch: launch),
          ],
        ),
      ),
    );
  }
}

class _HelpItem extends StatelessWidget {
  const _HelpItem({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: colors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    body,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
