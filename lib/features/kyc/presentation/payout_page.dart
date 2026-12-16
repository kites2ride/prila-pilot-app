import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pilot/core/errors/app_failure.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/features/kyc/data/kyc_repository.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// Optional payout setup (bank account or UPI). Used during sign-up and later from Earnings.
/// The server stores the account number encrypted and only ever sends back the last 4 digits.
class PayoutPage extends ConsumerStatefulWidget {
  const PayoutPage({super.key});

  @override
  ConsumerState<PayoutPage> createState() => _PayoutPageState();
}

class _PayoutPageState extends ConsumerState<PayoutPage> {
  var _method = 'bank';
  final _holder = TextEditingController();
  final _account = TextEditingController();
  final _confirm = TextEditingController();
  final _ifsc = TextEditingController();
  final _upi = TextEditingController();
  var _busy = false;
  var _touchedMethod = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Open on the method already saved (UPI pilots used to see an empty Bank form).
    ref.read(payoutProvider.future).then((p) {
      if (mounted && !_touchedMethod && p.set && (p.method == 'upi' || p.method == 'bank')) {
        setState(() => _method = p.method!);
      }
    }).catchError((_) {});
  }

  @override
  void dispose() {
    for (final c in [_holder, _account, _confirm, _ifsc, _upi]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _ready => _method == 'upi'
      ? _upi.text.trim().contains('@')
      : _holder.text.trim().length >= 2 &&
          _account.text.trim().length >= 9 &&
          _confirm.text.trim() == _account.text.trim() &&
          _ifsc.text.trim().length == 11;

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(kycRepositoryProvider).savePayout(
            _method == 'upi'
                ? {'method': 'upi', 'upiId': _upi.text.trim()}
                : {
                    'method': 'bank',
                    'holderName': _holder.text.trim(),
                    'accountNumber': _account.text.trim(),
                    'confirmAccountNumber': _confirm.text.trim(),
                    'ifsc': _ifsc.text.trim().toUpperCase(),
                  },
          );
      ref.invalidate(payoutProvider);
      ref.invalidate(kycStatusProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.obPayoutSaved)));
      context.pop();
    } catch (e) {
      if (mounted) setState(() => _error = e is AppFailure ? e.message : l10n.errorGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final current = ref.watch(payoutProvider).valueOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.obPayoutTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (current != null && current.set) ...[
            Text(l10n.obPayoutOnFile(current.label), style: TextStyle(color: colors.muted, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
          ],
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'bank', label: Text(l10n.obBank)),
              ButtonSegment(value: 'upi', label: Text(l10n.obUpi)),
            ],
            selected: {_method},
            onSelectionChanged: (s) => setState(() {
              _touchedMethod = true;
              _method = s.first;
            }),
          ),
          const SizedBox(height: 16),
          if (_method == 'bank') ...[
            TextField(
              controller: _holder,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.obHolder),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _account,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 18,
              decoration: InputDecoration(labelText: l10n.obAccount, counterText: ''),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _confirm,
              keyboardType: TextInputType.number,
              maxLength: 18,
              decoration: InputDecoration(labelText: l10n.obAccountConfirm, counterText: ''),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ifsc,
              textCapitalization: TextCapitalization.characters,
              maxLength: 11,
              decoration: InputDecoration(labelText: l10n.obIfsc, counterText: ''),
              onChanged: (_) => setState(() {}),
            ),
          ] else
            TextField(
              controller: _upi,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: InputDecoration(labelText: l10n.obUpiId, hintText: 'name@upi'),
              onChanged: (_) => setState(() {}),
            ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: TextStyle(color: colors.danger)),
          ],
          const SizedBox(height: 16),
          PrilaPrimaryButton(label: l10n.obPayoutSave, loading: _busy, onPressed: _ready && !_busy ? _save : null),
          const SizedBox(height: 8),
          TextButton(onPressed: () => context.pop(), child: Text(l10n.skipForNow)),
        ],
      ),
    );
  }
}
