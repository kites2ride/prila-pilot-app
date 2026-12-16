import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pilot/core/support/support_config.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/auth/presentation/login_help_sheet.dart'
    show UriLauncher, whatsappDigits;
import 'package:pilot/features/support/domain/help_context.dart';
import 'package:pilot/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Call + WhatsApp support, the only place helpline numbers are dialled from (numbers come from
/// [supportConfigProvider]). The prefilled WhatsApp text depends on [helpContext]; a ride context names the trip.
class SupportContactButtons extends ConsumerWidget {
  const SupportContactButtons({
    super.key,
    this.helpContext = const HelpContext.general(),
    this.launch = defaultLaunch,
  });

  final HelpContext helpContext;
  final UriLauncher launch;

  static Future<bool> defaultLaunch(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  Future<void> _run(BuildContext context, Uri? uri, String failMessage) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = uri != null && await launch(uri);
    if (!ok) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failMessage)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cfg = ref.watch(supportConfigProvider);
    final phone = cfg.phone;
    final waNumber = cfg.whatsAppOrPhone;
    final message = switch (helpContext) {
      PreLoginHelp() => l10n.whatsappSupportMessage,
      KycHelp() => l10n.supportWhatsappKycMessage,
      RideHelp(:final rideId) || ActiveRideHelp(:final rideId) => l10n.supportWhatsappRideMessage(rideId),
      GeneralHelp() => l10n.supportWhatsappPilotMessage,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Btn(
          key: const Key('support-call'),
          icon: LucideIcons.phone,
          label: l10n.callSupport,
          filled: true,
          onTap: () => _run(
            context,
            phone.isNotEmpty ? Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[^\d+]'), '')) : null,
            l10n.supportCallUnavailable,
          ),
        ),
        const SizedBox(height: 10),
        _Btn(
          key: const Key('support-whatsapp'),
          icon: LucideIcons.messageCircle,
          label: l10n.whatsappSupport,
          filled: false,
          onTap: () => _run(
            context,
            waNumber.isNotEmpty ? Uri.https('wa.me', '/${whatsappDigits(waNumber)}', {'text': message}) : null,
            l10n.supportWhatsappUnavailable,
          ),
        ),
      ],
    );
  }
}

class _Btn extends StatelessWidget {
  const _Btn({super.key, required this.icon, required this.label, required this.filled, required this.onTap});
  final IconData icon;
  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    final fg = filled ? colors.onPrimary : colors.primary;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: filled ? colors.primary : colors.border),
    );
    return Material(
      color: filled ? colors.primary : colors.surface,
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: fg),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
