import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformViewCreatedCallback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/home/presentation/order_card.dart';
import 'package:pilot/features/rides/presentation/active_ride_page.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// Map stand-in: no native view in tests.
class _NoMaps extends MethodChannelGoogleMapsFlutter {
  @override
  Future<void> init(int mapId) async {}
  @override
  Future<void> updateMapConfiguration(
    MapConfiguration configuration, {
    required int mapId,
  }) async {}
  @override
  Future<void> updateMarkers(
    MarkerUpdates markerUpdates, {
    required int mapId,
  }) async {}
  @override
  Future<void> animateCamera(
    CameraUpdate cameraUpdate, {
    required int mapId,
  }) async {}
  @override
  Future<void> setMapStyle(String? mapStyle, {required int mapId}) async {}
  @override
  Widget buildViewWithConfiguration(
    int creationId,
    PlatformViewCreatedCallback onPlatformViewCreated, {
    required MapWidgetConfiguration widgetConfiguration,
    MapConfiguration mapConfiguration = const MapConfiguration(),
    MapObjects mapObjects = const MapObjects(),
  }) => const SizedBox.expand();
}

Widget _host(Widget child, {Locale locale = const Locale('en')}) =>
    ProviderScope(
      child: MaterialApp(
        theme: PrilaTheme.light(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );

Map<String, dynamic> _ride(Duration inFuture) => {
  'id': 'r1',
  'serviceType': 'bike',
  'paymentMethod': 'cash',
  'fareTotalPaise': 4425,
  'pilotNetPaise': 3800,
  'distanceM': 5200,
  'pickup': {'name': 'Hitech City', 'lat': 17.44, 'lng': 78.38},
  'drop': {'name': 'Charminar', 'lat': 17.36, 'lng': 78.47},
  'acceptDeadlineAt': DateTime.now().add(inFuture).toUtc().toIso8601String(),
};

void main() {
  setUpAll(() => GoogleMapsFlutterPlatform.instance = _NoMaps());

  testWidgets('Skip is a >=48dp target and the countdown reads >=20sp bold', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        OrderCard(
          ride: _ride(const Duration(seconds: 20)),
          onSkip: () async {},
          onAccept: () async => true,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Skip'), findsOneWidget);
    final box = tester.getSize(find.byKey(const Key('skip_ride_button')));
    expect(box.width, greaterThanOrEqualTo(48));
    expect(box.height, greaterThanOrEqualTo(48));
    final t = tester.widget<Text>(
      find.byKey(const ValueKey('offer-countdown')),
    );
    expect(t.style!.fontSize, greaterThanOrEqualTo(20));
    expect(t.style!.fontWeight, FontWeight.w800);
    await tester.pumpWidget(const SizedBox()); // stop the countdown timer
  });

  testWidgets(
    'Accept locks with "Offer expired" when the countdown hits zero',
    (tester) async {
      var accepts = 0;
      await tester.pumpWidget(
        _host(
          OrderCard(
            ride: _ride(const Duration(milliseconds: 1500)),
            onSkip: () async {},
            onAccept: () async {
              accepts++;
              return true;
            },
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Accept Ride'), findsOneWidget);

      // DateTime.now() is not faked by pump(): let real time pass the deadline, then tick the countdown.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2200)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Offer expired'), findsOneWidget);
      expect(find.text('Accept Ride'), findsNothing);
      // The locked button must not call accept.
      await tester.tap(
        find.byKey(const Key('accept_ride_button')),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(accepts, 0);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('Telugu expired label shows', (tester) async {
    await tester.pumpWidget(
      _host(
        OrderCard(
          ride: _ride(const Duration(seconds: 1)),
          onSkip: () async {},
          onAccept: () async => true,
        ),
        locale: const Locale('te'),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 1500)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('ఆఫర్ గడువు ముగిసింది'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('trip SOS is a >=48dp target with a >=12sp label', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(Center(child: TripSosButton(onPressed: () => taps++))),
    );
    final size = tester.getSize(find.byType(TripSosButton));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
    expect(
      tester.widget<Text>(find.text('SOS')).style!.fontSize,
      greaterThanOrEqualTo(12),
    );
    await tester.tap(find.byType(TripSosButton));
    expect(taps, 1);
  });
}
