import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pilot/core/errors/app_failure.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/features/kyc/data/kyc_repository.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// Last step: a short visual checklist of rules, then "Submit for verification".
class RulesPage extends ConsumerStatefulWidget {
  const RulesPage({super.key});

  @override
  ConsumerState<RulesPage> createState() => _RulesPageState();
}

class _RulesPageState extends ConsumerState<RulesPage> {
  var _agreed = false;
  var _busy = false;
  String? _error;

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(kycRepositoryProvider).submit();
      if (mounted) context.go('/kyc-review');
    } catch (e) {
      // KYC_PENDING: replacing the last rejected document already put the application back in review.
      if (e is AppFailure && e.code == 'KYC_PENDING') {
        ref.invalidate(kycStatusProvider);
        if (mounted) context.go('/kyc-review');
        return;
      }
      if (mounted) setState(() => _error = e is AppFailure ? e.message : AppLocalizations.of(context).errorGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final rules = [
      (Icons.sports_motorsports_outlined, l10n.obRule1),
      (Icons.block, l10n.obRule2),
      (Icons.pin_outlined, l10n.obRule3),
      (Icons.verified_outlined, l10n.obRule4),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.obRulesTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (final r in rules)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(border: Border.all(color: colors.border), borderRadius: BorderRadius.circular(14)),
              child: Row(
                children: [
                  Icon(r.$1, color: colors.pickup),
                  const SizedBox(width: 14),
                  Expanded(child: Text(r.$2, style: const TextStyle(fontWeight: FontWeight.w600))),
                ],
              ),
            ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _agreed,
            onChanged: _busy ? null : (v) => setState(() => _agreed = v == true),
            title: Text(l10n.obAgree),
          ),
          if (_error != null) Text(_error!, style: TextStyle(color: colors.danger)),
          const SizedBox(height: 12),
          PrilaPrimaryButton(label: l10n.obSubmit, loading: _busy, onPressed: _agreed && !_busy ? _submit : null),
        ],
      ),
    );
  }
}
