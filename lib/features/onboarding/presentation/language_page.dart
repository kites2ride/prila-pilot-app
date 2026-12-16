import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pilot/core/locale/locale_controller.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// First launch: pick English or Telugu. Each language is written in its own script.
class LanguagePage extends ConsumerStatefulWidget {
  const LanguagePage({super.key});

  @override
  ConsumerState<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends ConsumerState<LanguagePage> {
  String _code = 'en';

  static const _options = [('en', 'English'), ('te', 'తెలుగు')];

  /// Shown before a language is chosen, so it names both. In English the two halves are identical, so say it once.
  static String _bilingualTitle(String local) =>
      local == 'Choose your language' ? 'Choose your language / మీ భాషను ఎంచుకోండి' : 'Choose your language / $local';

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              Text(_bilingualTitle(l10n.obLangTitle),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 24),
              for (final o in _options)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => setState(() => _code = o.$1),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _code == o.$1 ? colors.primary : colors.border, width: _code == o.$1 ? 2 : 1),
                      ),
                      child: Row(
                        children: [
                          Expanded(child: Text(o.$2, style: Theme.of(context).textTheme.titleLarge)),
                          if (_code == o.$1) Icon(Icons.check_circle, color: colors.pickup),
                        ],
                      ),
                    ),
                  ),
                ),
              const Spacer(),
              PrilaPrimaryButton(
                label: l10n.obContinue,
                onPressed: () async {
                  await ref.read(localeProvider.notifier).choose(_code);
                  if (context.mounted) context.go('/permissions');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
