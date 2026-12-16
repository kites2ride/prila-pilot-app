import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pilot/features/support/application/help_router.dart';
import 'package:pilot/features/support/domain/help_context.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// App-bar Help icon. Routes through [HelpRouter] with the given [help] context.
class HelpIconButton extends StatelessWidget {
  const HelpIconButton({super.key, required this.help});
  final HelpContext help;

  @override
  Widget build(BuildContext context) => IconButton(
    key: const Key('help-button'),
    tooltip: AppLocalizations.of(context).helpLabel,
    icon: const Icon(LucideIcons.headset),
    onPressed: () => HelpRouter.open(context, help),
  );
}
