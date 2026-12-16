import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilot/core/support/support_config.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pilot/features/support/domain/help_context.dart';
import 'package:pilot/core/widgets/maps_consent_sheet.dart';
import 'package:pilot/core/widgets/permission_sheet.dart';
import 'package:pilot/features/money/presentation/earnings_tab.dart';
import 'package:pilot/features/rides/domain/ride_details_view.dart';
import 'package:pilot/features/rides/presentation/ride_details_page.dart';
import 'package:pilot/features/support/domain/faq_topic.dart';
import 'package:pilot/features/support/presentation/faq_article_page.dart';
import 'package:pilot/features/support/presentation/support_page.dart';
import 'package:pilot/l10n/app_localizations.dart';

const _rideId = '65a1b2c3d4e5f60718293a4b';

final _earnings = {
  'range': 'today',
  'trips': 1,
  'netPaise': 10600,
  'commissionPaise': 0,
  'grossPaise': 10600,
  'chart': <Map<String, dynamic>>[],
  'transactions': [
    {'type': 'pilot_net', 'amountPaise': 10600, 'rideId': _rideId, 'at': '2026-12-15T12:47:00.000Z', 'meta': {'cash': false}},
    {'type': 'payout', 'amountPaise': 5000, 'rideId': null, 'at': '2026-12-15T10:00:00.000Z'},
  ],
};

final _ride = {
  'id': _rideId,
  'status': 'completed',
  'serviceType': 'bike',
  'distanceM': 7000,
  'durationSec': 1500,
  'actualDistanceM': 7560,
  'actualDurationSec': 1582,
  'pilotNetPaise': 10600,
  'commissionPaise': 0,
  'completedAt': '2026-12-15T12:47:00.000Z',
  'pickup': {'name': 'Hitech City Metro Station', 'address': 'Madhapur'},
  'drop': {'name': 'Charminar', 'address': 'Ghansi Bazaar'},
  'fare': {'baseFarePaise': 2500, 'distancePaise': 7000, 'timePaise': 1000, 'normalFarePaise': 10600, 'totalPaise': 10600, 'minimumFarePaise': 3000},
};

late SharedPreferences _prefs;

Widget _app(Widget home, {ThemeData? theme, Locale locale = const Locale('en'), double scale = 1}) => ProviderScope(
  overrides: [
    sharedPreferencesProvider.overrideWithValue(_prefs),
    earningsProvider.overrideWith((ref) async => _earnings),
    rideDetailsProvider.overrideWith((ref, id) async => RideDetailsView.fromJson(_ride)),
  ],
  child: MaterialApp(
    theme: theme ?? PrilaTheme.light(),
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (c, child) => MediaQuery(
      data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: home,
  ),
);

void _tall(WidgetTester t) {
  t.view.physicalSize = const Size(360 * 3, 1600 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({SupportConfigRepository.phoneKey: '+919876543210'});
    _prefs = await SharedPreferences.getInstance();
  });

  testWidgets('Earnings trip → Ride Details → Rate Card; Help → Support → Yes/No', (tester) async {
    _tall(tester);
    await tester.pumpWidget(_app(const Scaffold(body: EarningsTab())));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    // Only the trip row is tappable; payout is not.
    await tester.tap(find.text('Trip earnings'));
    await tester.pumpAndSettle();

    expect(find.text('Bike Ride Details'), findsOneWidget);
    expect(find.byKey(const Key('ride-stamp')), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.byKey(const Key('ride-earning')), findsOneWidget);
    expect(find.text('₹106'), findsNWidgets(3)); // headline + Customer Fare + Total Earning
    expect(find.text('₹0 Commission'), findsOneWidget);
    expect(find.text('₹14.02 per km earned'), findsOneWidget);
    expect(find.text('Pickup and Drop info'), findsOneWidget);
    expect(find.text('Payment info'), findsOneWidget);
    expect(find.text('Total Earning'), findsOneWidget);
    expect(find.byType(Image), findsNothing);

    await tester.tap(find.byKey(const Key('view-rate-card')));
    await tester.pumpAndSettle();
    expect(find.text('Rate Card'), findsOneWidget);
    expect(find.text('Base fare'), findsOneWidget);
    expect(find.text('Per km'), findsOneWidget);
    expect(find.text('Waiting charge'), findsWidgets);
    expect(find.text('Platform fee'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10)); // dismiss sheet
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('ride-help')));
    await tester.pumpAndSettle();
    expect(find.text('Help & Support'), findsOneWidget);
    expect(find.byKey(const Key('ride-id-pill')), findsOneWidget);
    expect(find.textContaining('#PRL18293A4B'), findsWidgets);

    await tester.tap(find.text('Report a fare or trip issue'));
    await tester.pumpAndSettle();
    expect(find.text('Was it helpful?'), findsOneWidget);
    expect(find.byKey(const Key('faq-thanks')), findsNothing);
    await tester.tap(find.byKey(const Key('faq-yes')));
    await tester.pump();
    expect(find.text('Thanks for letting us know.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('faq-no')));
    await tester.pump();
    expect(find.textContaining('Sorry about that'), findsOneWidget);
    expect(find.byKey(const Key('support-call')), findsOneWidget);
    expect(find.byKey(const Key('support-whatsapp')), findsOneWidget);
  });

  testWidgets('non-trip ledger rows do not open Ride Details', (tester) async {
    _tall(tester);
    await tester.pumpWidget(_app(const Scaffold(body: EarningsTab())));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Payout'));
    await tester.pumpAndSettle();
    expect(find.byType(RideDetailsPage), findsNothing);
  });

  testWidgets('WhatsApp support text names the Ride ID', (tester) async {
    _tall(tester);
    final launched = <Uri>[];
    await tester.pumpWidget(
      _app(
        FaqArticlePage(
          topic: FaqTopic.issue,
          helpContext: const HelpContext.ride('#PRL18293A4B'),
          launch: (u) async {
            launched.add(u);
            return true;
          },
        ),
      ),
    );
    // No fetch in the test → the cached config number is used, and the text names the ride.
    await tester.ensureVisible(find.byKey(const Key('support-whatsapp')));
    await tester.tap(find.byKey(const Key('support-whatsapp')));
    await tester.pump();
    expect(launched.single.host, 'wa.me');
    expect(launched.single.queryParameters['text'], contains('#PRL18293A4B'));
  });

  testWidgets('registration article lists required documents', (tester) async {
    _tall(tester);
    await tester.pumpWidget(_app(const FaqArticlePage(topic: FaqTopic.register)));
    expect(find.text('Documents you need'), findsOneWidget);
    expect(find.text('Vehicle RC'), findsOneWidget);
  });

  for (final (name, theme) in [('light', PrilaTheme.light()), ('dark', PrilaTheme.dark())]) {
    for (final locale in const [Locale('en'), Locale('te')]) {
      testWidgets('Support, FAQ, Ride Details, sheets: no overflow, no images ($name, ${locale.languageCode})', (tester) async {
        tester.view.physicalSize = const Size(320 * 3, 1800 * 3);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        for (final page in <Widget>[
          const SupportPage(helpContext: HelpContext.ride('#PRL18293A4B')),
          const FaqArticlePage(topic: FaqTopic.register, helpContext: HelpContext.ride('#PRL18293A4B')),
          const RideDetailsPage(rideId: _rideId),
          Builder(
            builder: (c) => Scaffold(
              body: Column(
                children: [
                  TextButton(onPressed: () => MapsConsentSheet.show(c), child: const Text('maps')),
                  TextButton(onPressed: () => PermissionSheet.location(c), child: const Text('perm')),
                ],
              ),
            ),
          ),
        ]) {
          await tester.pumpWidget(_app(page, theme: theme, locale: locale, scale: 1.3));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$page');
          expect(find.byType(Image), findsNothing);
          if (find.text('maps').evaluate().isNotEmpty) {
            await tester.tap(find.text('maps'));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            expect(find.byKey(const Key('maps-agree')), findsOneWidget);
            expect(find.byType(Image), findsNothing);
            await tester.tap(find.byKey(const Key('maps-not-now')));
            await tester.pumpAndSettle();
            await tester.tap(find.text('perm'));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            expect(find.byKey(const Key('perm-allow')), findsOneWidget);
            expect(find.byKey(const Key('perm-cancel')), findsOneWidget);
          }
        }
      });
    }
  }

  testWidgets('Maps consent: I Agree resolves true, Not now resolves false', (tester) async {
    _tall(tester);
    bool? result;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (c) => Scaffold(
            body: TextButton(
              onPressed: () async => result = await MapsConsentSheet.show(c),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Use Maps inside the Prila Pilot App'), findsOneWidget);
    await tester.tap(find.byKey(const Key('maps-agree')));
    await tester.pumpAndSettle();
    expect(result, isTrue);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('maps-not-now')));
    await tester.pumpAndSettle();
    expect(result, isFalse);
  });
}
