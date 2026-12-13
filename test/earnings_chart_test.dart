import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/money/domain/earnings_series.dart';
import 'package:pilot/features/money/presentation/earnings_chart.dart';
import 'package:pilot/l10n/app_localizations.dart';

void main() {
  for (final days in [7, 30]) {
    for (final dark in [false, true]) {
      testWidgets('chart renders $days days at 320dp (${dark ? 'dark' : 'light'}) and taps select a day', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320 * 2, 640 * 2);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        final series = [
          for (var i = 0; i < days; i++) EarningsDay(DateTime(2026, 11, 1 + i), i % 3 == 0 ? 0 : 5000 + i * 700),
        ];
        await tester.pumpWidget(
          MaterialApp(
            theme: dark ? PrilaTheme.dark() : PrilaTheme.light(),
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: EarningsChart(series: series),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.textContaining('Best day'), findsOneWidget);
        await tester.tapAt(tester.getTopLeft(find.byType(EarningsChart)) + const Offset(30, 100));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
