import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/money/presentation/reviews_tab.dart';
import 'package:pilot/l10n/app_localizations.dart';

void main() {
  testWidgets('shows breakdown + compliments and never a route or time', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          reviewsProvider.overrideWith(
            (ref) async => {
              'average': 4.8,
              'count': 126,
              'breakdown': {'5': 96, '4': 20, '3': 6, '2': 2, '1': 2},
              'compliments': {'polite': 58, 'on_time': 47},
              'items': [
                {
                  'rating': 5,
                  'tags': ['on_time'],
                  'serviceType': 'bike',
                  // Even if an old server still sends these, they must not render.
                  'pickup': 'Hitech City Metro Station',
                  'drop': 'Charminar',
                  'at': '2026-12-15T18:10:00',
                },
              ],
            },
          ),
        ],
        child: MaterialApp(
          theme: PrilaTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: ReviewsTab()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('4.8 ★'), findsOneWidget);
    expect(find.text('Based on 126 rated trips'), findsOneWidget);
    for (final s in ['5★', '4★', '3★', '2★', '1★']) {
      expect(find.text(s), findsOneWidget);
    }
    expect(find.text('96'), findsOneWidget);
    expect(find.text('Rider compliments'), findsOneWidget);
    expect(find.text('Polite'), findsOneWidget);
    expect(find.text('58'), findsOneWidget);
    expect(find.textContaining('Hitech'), findsNothing);
    expect(find.textContaining('Charminar'), findsNothing);
    expect(find.textContaining('6:10'), findsNothing);
  });
}
