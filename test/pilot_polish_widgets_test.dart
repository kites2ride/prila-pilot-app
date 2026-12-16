import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/account/domain/pilot_profile_view.dart';
import 'package:pilot/features/account/presentation/kyc_badge_pill.dart';
import 'package:pilot/features/money/presentation/reviews_tab.dart';
import 'package:pilot/l10n/app_localizations.dart';

Widget _host(
  ThemeData theme,
  Widget child, {
  double scale = 1.3,
  Locale locale = const Locale('en'),
}) => ProviderScope(
  overrides: [
    reviewsProvider.overrideWith(
      (ref) async => {
        'average': 4.5,
        'count': 1,
        'items': [
          {
            'rating': 5,
            'tags': ['on_time', 'knew_route', 'late', 'brand_new_tag'],
            'serviceType': 'bike',
            'at': '2026-12-13T10:05:00.000Z',
            'pickup': '693V+VRX Hanamkonda Chowrasta, Hanamkonda, Telangana 506001, India',
            'drop': 'Kazipet Railway Station',
          },
        ],
      },
    ),
  ],
  child: MaterialApp(
    theme: theme,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, c) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: c!,
    ),
    home: Scaffold(extendBody: true, body: child),
  ),
);

void main() {
  for (final entry in {
    'light': PrilaTheme.light(),
    'dark': PrilaTheme.dark(),
  }.entries) {
    for (final locale in const [Locale('en'), Locale('te')]) {
      testWidgets(
        'Reviews renders clean copy, no overflow at 1.3x, 320dp (${entry.key}, ${locale.languageCode})',
        (tester) async {
          tester.view.physicalSize = const Size(320 * 3, 1400 * 3); // tall: list is lazy
          tester.view.devicePixelRatio = 3;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            _host(entry.value, const ReviewsTab(), locale: locale),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          if (locale.languageCode == 'en') {
            expect(find.text('Based on 1 rated trip'), findsOneWidget);
            expect(find.text('On time'), findsNWidgets(2)); // compliment chip + review tag
            expect(find.text('Knew the route'), findsNWidgets(2));
            expect(find.text('Late'), findsOneWidget);
            expect(find.text('Brand new tag'), findsOneWidget);
            expect(find.text('Bike'), findsOneWidget);
            expect(find.textContaining('on_time'), findsNothing);
            expect(find.textContaining('Hanamkonda'), findsNothing);
            expect(find.textContaining('Kazipet'), findsNothing);
            expect(find.textContaining('Dec'), findsNothing);
          }
        },
      );
    }

    testWidgets('KYC pill fits at 1.3x (${entry.key})', (tester) async {
      tester.view.physicalSize = const Size(320 * 3, 640 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _host(
          entry.value,
          Column(
            children: [for (final b in KycBadge.values) KycBadgePill(badge: b)],
          ),
          locale: const Locale('te'),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
