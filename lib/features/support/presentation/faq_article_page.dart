import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/prila_card.dart';
import 'package:pilot/features/auth/presentation/login_help_sheet.dart' show UriLauncher;
import 'package:pilot/features/support/domain/faq_topic.dart';
import 'package:pilot/features/support/domain/help_context.dart';
import 'package:pilot/features/support/presentation/support_contact_buttons.dart';
import 'package:pilot/features/support/presentation/support_page.dart' show RideIdPill;
import 'package:pilot/l10n/app_localizations.dart';

/// One help article: bold question, bulleted steps, optional documents checklist, "Was it helpful?".
class FaqArticlePage extends ConsumerStatefulWidget {
  const FaqArticlePage({super.key, required this.topic, this.helpContext = const HelpContext.general(), this.launch});

  final FaqTopic topic;
  final HelpContext helpContext;
  final UriLauncher? launch;

  static Future<void> open(BuildContext context, FaqTopic topic, {HelpContext helpContext = const HelpContext.general()}) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => FaqArticlePage(topic: topic, helpContext: helpContext)),
      );

  @override
  ConsumerState<FaqArticlePage> createState() => _FaqArticlePageState();
}

class _FaqArticlePageState extends ConsumerState<FaqArticlePage> {
  /// null = not answered; true = Yes; false = No. Stays on the phone (no endpoint collects it).
  bool? _helpful;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final t = widget.topic;
    final docs = t.docs(l10n);
    final rideId = switch (widget.helpContext) {
      RideHelp(:final rideId) when t.usesRideId => rideId,
      _ => null,
    };

    Widget heading(String s) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(s, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: colors.primary)),
    );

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
            if (rideId != null) ...[RideIdPill(rideId: rideId), const SizedBox(height: 16)],
            Text(
              t.title(l10n),
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.25, color: colors.primary),
            ),
            const SizedBox(height: 8),
            Text(t.intro(l10n), style: TextStyle(fontSize: 14, height: 1.45, color: colors.muted)),
            heading(l10n.faqSteps),
            PrilaCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (final s in t.steps(l10n)) _Bullet(text: s)],
              ),
            ),
            if (docs.isNotEmpty) ...[
              heading(l10n.faqDocsNeeded),
              PrilaCard(
                child: Column(
                  children: [
                    for (final d in docs)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(LucideIcons.circleCheck, size: 18, color: colors.pickup),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                d,
                                style: TextStyle(fontSize: 14, height: 1.4, color: colors.primary),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            PrilaCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.faqWasHelpful,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: colors.primary),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _VoteButton(
                          key: const Key('faq-yes'),
                          icon: LucideIcons.thumbsUp,
                          label: l10n.faqYes,
                          selected: _helpful == true,
                          onTap: () => setState(() => _helpful = true),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _VoteButton(
                          key: const Key('faq-no'),
                          icon: LucideIcons.thumbsDown,
                          label: l10n.faqNo,
                          selected: _helpful == false,
                          onTap: () => setState(() => _helpful = false),
                        ),
                      ),
                    ],
                  ),
                  if (_helpful != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _helpful! ? l10n.faqThanksYes : l10n.faqThanksNo,
                      key: const Key('faq-thanks'),
                      style: TextStyle(fontSize: 13, height: 1.4, color: colors.muted),
                    ),
                  ],
                ],
              ),
            ),
            heading(l10n.supportLiveHelp),
            SupportContactButtons(
              helpContext: widget.helpContext,
              launch: widget.launch ?? SupportContactButtons.defaultLaunch,
            ),
          ],
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(shape: BoxShape.circle, color: colors.primary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: TextStyle(fontSize: 14, height: 1.45, color: colors.primary))),
        ],
      ),
    );
  }
}

class _VoteButton extends StatelessWidget {
  const _VoteButton({super.key, required this.icon, required this.label, required this.selected, required this.onTap});
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    final fg = selected ? colors.onPrimary : colors.primary;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(999),
      side: BorderSide(color: selected ? colors.primary : colors.border),
    );
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.primary : colors.surface,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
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
      ),
    );
  }
}
