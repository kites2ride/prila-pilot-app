import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilot/features/money/domain/transaction_view.dart';
import 'package:pilot/l10n/app_localizations.dart';

void main() {
  testWidgets('ledger codes become plain words with the right sign', (tester) async {
    late AppLocalizations l10n;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (context) {
            l10n = AppLocalizations.of(context);
            return const SizedBox();
          },
        ),
      ),
    );

    final net = txView(l10n, {
      'type': 'pilot_net',
      'amountPaise': 3700,
      'at': '2026-11-26T10:12:00.000Z',
      'meta': {'cash': true},
    })!;
    expect(net.title, 'Trip earnings');
    expect(net.signedPaise, 3700);
    expect(net.subtitle, contains('Cash trip'));
    expect(net.title, isNot(contains('_')));

    final fee = txView(l10n, {'type': 'platform_commission', 'amountPaise': 500})!;
    expect(fee.title, 'Platform commission');
    expect(fee.signedPaise, -500);
    expect(fee.isCredit, isFalse);

    // Gross fare only repeats net + commission, so it is not listed.
    expect(txView(l10n, {'type': 'ride_gross', 'amountPaise': 4200}), isNull);

    // Unknown future codes are still readable.
    expect(txView(l10n, {'type': 'some_new_type', 'amountPaise': 100})!.title, 'Some new type');
    expect(txView(l10n, {'type': 'adjustment', 'amountPaise': -200})!.signedPaise, -200);
  });
}
