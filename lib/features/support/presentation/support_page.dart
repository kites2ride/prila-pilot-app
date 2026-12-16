import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/prila_card.dart';
import 'package:pilot/features/auth/presentation/login_help_sheet.dart' show UriLauncher;
import 'package:pilot/features/support/domain/faq_topic.dart';
import 'package:pilot/features/support/domain/help_context.dart';
import 'package:pilot/features/support/presentation/faq_article_page.dart';
import 'package:pilot/features/support/presentation/support_contact_buttons.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// Text-only help centre. One page for every non-live context: [helpContext] picks the topics (and, for a
/// trip, the Ride ID pill). Opened only through `HelpRouter.open`, so it also works before sign-in.
class SupportPage extends ConsumerWidget {
  const SupportPage({super.key, this.helpContext = const HelpContext.general(), this.launch});

  final HelpContext helpContext;
  final UriLauncher? launch;

  String? get _rideId => switch (helpContext) {
    RideHelp(:final rideId) => rideId,
    _ => null,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(l10n.supportTitle),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (_rideId != null) ...[
              RideIdPill(rideId: _rideId!),
              const SizedBox(height: 16),
            ],
            Text(
              l10n.supportChooseTopic,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: colors.primary),
            ),
            const SizedBox(height: 10),
            for (final t in FaqTopic.forContext(helpContext))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: PrilaCard(
                  onTap: () => FaqArticlePage.open(context, t, helpContext: helpContext),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  child: Row(
                    children: [
                      Icon(t.icon, size: 20, color: colors.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          t.title(l10n),
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: colors.primary),
                        ),
                      ),
                      Icon(LucideIcons.chevronRight, size: 18, color: colors.muted),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              l10n.supportLiveHelp,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: colors.primary),
            ),
            const SizedBox(height: 10),
            SupportContactButtons(
              helpContext: helpContext,
              launch: launch ?? SupportContactButtons.defaultLaunch,
            ),
          ],
        ),
      ),
    );
  }
}

/// Flat pill naming the trip support will look at: "Ride ID  #PRL1A2B3C4D", 1dp theme border.
class RideIdPill extends StatelessWidget {
  const RideIdPill({super.key, required this.rideId});
  final String rideId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          key: const Key('ride-id-pill'),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: ShapeDecoration(
            color: colors.subtle,
            shape: StadiumBorder(side: BorderSide(color: colors.border)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.receipt, size: 16, color: colors.primary),
              const SizedBox(width: 8),
              Text(l10n.supportRideIdLabel, style: TextStyle(fontSize: 13, color: colors.muted)),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  rideId,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: colors.primary, fontFeatures: PrilaTheme.tabular),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(l10n.supportRideBannerBody, style: TextStyle(fontSize: 13, height: 1.4, color: colors.muted)),
      ],
    );
  }
}
