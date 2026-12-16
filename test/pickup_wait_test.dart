import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformViewCreatedCallback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:pilot/core/errors/app_failure.dart';
import 'package:pilot/core/errors/error_text.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/rides/data/navigation_launcher.dart';
import 'package:pilot/features/rides/data/ride_repository.dart';
import 'package:pilot/features/rides/domain/wait_info.dart';
import 'package:pilot/features/rides/presentation/active_ride_page.dart';
import 'package:pilot/features/rides/presentation/fare_breakdown.dart';
import 'package:pilot/features/rides/presentation/pickup_wait_timer.dart';
import 'package:pilot/l10n/app_localizations.dart';

class _NoMaps extends MethodChannelGoogleMapsFlutter {
  @override
  Future<void> init(int mapId) async {}
  @override
  Future<void> updateMapConfiguration(MapConfiguration configuration, {required int mapId}) async {}
  @override
  Future<void> updateMarkers(MarkerUpdates markerUpdates, {required int mapId}) async {}
  @override
  Future<void> updatePolylines(PolylineUpdates polylineUpdates, {required int mapId}) async {}
  @override
  Future<void> animateCamera(CameraUpdate cameraUpdate, {required int mapId}) async {}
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

Widget _host(Widget child, {Locale locale = const Locale('en'), ThemeData? theme, List<Override> overrides = const []}) =>
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: theme ?? PrilaTheme.light(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Center(child: child)),
      ),
    );

class _Clock {
  _Clock(this.t);
  DateTime t;
  DateTime call() => t;
}

/// Records what Arrived posted.
class _FakeRepo extends PilotRideRepository {
  _FakeRepo({this.failWith}) : super(Dio());
  final AppFailure? failWith;
  final calls = <({double? lat, double? lng})>[];
  final ride = <String, dynamic>{
    'id': 'r1',
    'status': 'pilot_assigned',
    'serviceType': 'bike',
    'paymentMethod': 'cash',
    'fareTotalPaise': 4000,
    'pickup': {'name': 'Hitech City'},
    'drop': {'name': 'Charminar'},
  };

  @override
  Future<Map<String, dynamic>> get(String id) async => ride;
  @override
  Future<Map<String, dynamic>?> active() async => null;
  @override
  Future<Map<String, dynamic>> arrived(String id, {double? lat, double? lng}) async {
    calls.add((lat: lat, lng: lng));
    if (failWith != null) throw failWith!;
    return {...ride, 'status': 'pilot_arrived', 'arrivedAt': DateTime.now().toUtc().toIso8601String()};
  }
}

void main() {
  setUpAll(() => GoogleMapsFlutterPlatform.instance = _NoMaps());
  final base = DateTime.utc(2026, 12, 16, 10, 0, 0);

  group('PickupWaitTimer', () {
    testWidgets('free grace shows a countdown, ticking each second', (t) async {
      final clock = _Clock(base.add(const Duration(seconds: 10)));
      final ride = {'arrivedAt': base.toIso8601String()};
      await t.pumpWidget(_host(PickupWaitTimer(ride: ride, now: clock.call)));
      expect(find.text('Free wait ends in 02:50'), findsOneWidget);
      clock.t = clock.t.add(const Duration(seconds: 1));
      await t.pump(const Duration(seconds: 1));
      expect(find.text('Free wait ends in 02:49'), findsOneWidget);
      expect(find.byKey(const ValueKey('wait-free')), findsOneWidget);
    });

    testWidgets('after grace: amber 1dp bordered billable pill with the rate', (t) async {
      final clock = _Clock(base.add(const Duration(seconds: 190)));
      await t.pumpWidget(_host(PickupWaitTimer(ride: {'arrivedAt': base.toIso8601String()}, now: clock.call)));
      expect(find.text('Billable wait 03:10 · ₹1/min'), findsOneWidget);
      final box = t.widget<Container>(find.byKey(const ValueKey('wait-billable')));
      final deco = box.decoration! as BoxDecoration;
      expect(deco.gradient, isNull);
      expect((deco.border! as Border).top.width, 1);
    });

    testWidgets('grace and rate come from the ride, with defaults when missing', (t) async {
      final clock = _Clock(base.add(const Duration(seconds: 70)));
      final ride = {
        'arrivedAt': base.toIso8601String(),
        'freeWaitSeconds': 60,
        'waitingPerMinutePaise': 150,
      };
      await t.pumpWidget(_host(PickupWaitTimer(ride: ride, now: clock.call)));
      expect(find.text('Billable wait 01:10 · ₹1.50/min'), findsOneWidget);
    });

    testWidgets('survives a rebuild / new ride payload with arrivedAt in the past', (t) async {
      final clock = _Clock(base.add(const Duration(seconds: 200)));
      Widget build(Map<String, dynamic> ride) => _host(PickupWaitTimer(ride: ride, now: clock.call));
      await t.pumpWidget(build({'arrivedAt': base.toIso8601String()}));
      expect(find.textContaining('03:20'), findsOneWidget);
      // Reconnect: brand-new State tree and payload; must not reset to 00:00.
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(build({'arrivedAt': base.toIso8601String()}));
      expect(find.textContaining('03:20'), findsOneWidget);
      expect(find.textContaining('00:00'), findsNothing);
    });

    testWidgets('falls back to the pilot_arrived timeline entry', (t) async {
      final clock = _Clock(base.add(const Duration(seconds: 5)));
      final ride = {
        'timeline': [
          {'to': 'pilot_arrived', 'at': base.toIso8601String()},
        ],
      };
      await t.pumpWidget(_host(PickupWaitTimer(ride: ride, now: clock.call)));
      expect(find.text('Free wait ends in 02:55'), findsOneWidget);
    });

    testWidgets('no stamp at all: counts from first sight, then keeps going', (t) async {
      final clock = _Clock(base);
      await t.pumpWidget(_host(PickupWaitTimer(ride: const {}, now: clock.call)));
      expect(find.text('Free wait ends in 03:00'), findsOneWidget);
      clock.t = base.add(const Duration(seconds: 181));
      await t.pump(const Duration(seconds: 1));
      expect(find.textContaining('Billable wait 03:01'), findsOneWidget);
    });

    testWidgets('Telugu and dark theme render without gradients', (t) async {
      final clock = _Clock(base.add(const Duration(seconds: 200)));
      await t.pumpWidget(
        _host(
          PickupWaitTimer(ride: {'arrivedAt': base.toIso8601String()}, now: clock.call),
          locale: const Locale('te'),
          theme: PrilaTheme.dark(),
        ),
      );
      expect(find.text('చార్జ్ అయ్యే వెయిటింగ్ 03:20 · ₹1/నిమి'), findsOneWidget);
    });
  });

  group('fare breakdown', () {
    final ride = {
      'fareTotalPaise': 5000,
      'pilotNetPaise': 5000,
      'fare': {'waitingPaise': 200},
    };

    testWidgets('waiting row only when > 0', (t) async {
      await t.pumpWidget(_host(FareBreakdownContent(ride: ride, promoPaise: 0)));
      expect(find.text('Waiting charge'), findsOneWidget);
      expect(find.text('₹2'), findsOneWidget);
      await t.pumpWidget(
        _host(FareBreakdownContent(ride: {...ride, 'fare': {'waitingPaise': 0}}, promoPaise: 0)),
      );
      expect(find.text('Waiting charge'), findsNothing);
      await t.pumpWidget(_host(FareBreakdownContent(ride: {...ride, 'fare': null}, promoPaise: 0)));
      expect(find.text('Waiting charge'), findsNothing);
    });

    testWidgets('unknown pilotNetPaise hides You earn instead of showing the rider fare', (t) async {
      await t.pumpWidget(
        _host(FareBreakdownContent(ride: {'fareTotalPaise': 5000, 'pilotNetPaise': null}, promoPaise: 0)),
      );
      expect(find.text('You earn'), findsNothing);
      expect(find.text('₹50'), findsOneWidget); // only the rider-pays row
      await t.pumpWidget(_host(FareBreakdownContent(ride: ride, promoPaise: 0)));
      expect(find.text('You earn'), findsOneWidget);
    });

    testWidgets('drop-off summary row only when > 0 (Telugu + dark)', (t) async {
      await t.pumpWidget(
        _host(WaitingChargeRow(ride: ride), locale: const Locale('te'), theme: PrilaTheme.dark()),
      );
      expect(find.text('వెయిటింగ్ చార్జ్'), findsOneWidget);
      await t.pumpWidget(_host(const WaitingChargeRow(ride: {'fare': {'waitingPaise': 0}})));
      expect(find.byType(Container), findsNothing);
    });
  });

  group('Arrived', () {
    testWidgets('posts lat/lng from the pilot position', (t) async {
      t.view.physicalSize = const Size(400, 1000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final repo = _FakeRepo();
      await t.pumpWidget(
        _host(
          const ActiveRidePage(rideId: 'r1'),
          overrides: [
            pilotRideRepositoryProvider.overrideWithValue(repo),
            pilotPositionProvider.overrideWith((ref) => Stream.value(const LatLng(17.99, 79.56))),
          ],
        ),
      );
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      final arrow = find.byIcon(Icons.double_arrow_rounded);
      final g = await t.startGesture(t.getCenter(arrow));
      await g.moveBy(const Offset(400, 0));
      await g.up();
      await t.pump(const Duration(milliseconds: 200));
      expect(repo.calls, hasLength(1));
      expect(repo.calls.single.lat, 17.99);
      expect(repo.calls.single.lng, 79.56);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('too-far rejection shows the localized message', (t) async {
      t.view.physicalSize = const Size(400, 1000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final repo = _FakeRepo(
        failWith: const ServerFailure('raw server text', code: 'PILOT_TOO_FAR_FROM_PICKUP', statusCode: 400),
      );
      await t.pumpWidget(
        _host(
          const ActiveRidePage(rideId: 'r1'),
          overrides: [
            pilotRideRepositoryProvider.overrideWithValue(repo),
            pilotPositionProvider.overrideWith((ref) => Stream.value(const LatLng(17.99, 79.56))),
          ],
        ),
      );
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      final g = await t.startGesture(t.getCenter(find.byIcon(Icons.double_arrow_rounded)));
      await g.moveBy(const Offset(400, 0));
      await g.up();
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('Move within 150m of the pickup point to mark Arrived'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    });
  });

  test('repository sends lat/lng, or {} when there is no fix', () async {
    final seen = <Object?>[];
    final dio = Dio()
      ..httpClientAdapter = _Capture((o) => seen.add(o));
    final repo = PilotRideRepository(dio);
    await repo.arrived('r1', lat: 1.5, lng: 2.5);
    await repo.arrived('r1');
    expect(seen[0], {'lat': 1.5, 'lng': 2.5});
    expect(seen[1], <String, dynamic>{});
  });

  test('too-far / location errors map to localized text', () async {
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    final te = await AppLocalizations.delegate.load(const Locale('te'));
    const far = ServerFailure('raw', code: 'PILOT_TOO_FAR_FROM_PICKUP', statusCode: 400);
    expect(arrivedErrorText(en, far), 'Move within 150m of the pickup point to mark Arrived');
    expect(arrivedErrorText(te, far), te.errTooFarFromPickup);
    expect(arrivedErrorText(en, const ServerFailure('x', code: 'LOCATION_UNAVAILABLE')), en.errLocationUnavailable);
    expect(arrivedErrorText(en, const ServerFailure('x', code: 'OTHER')), isNull);
  });

  test('WaitInfo defaults', () {
    final i = WaitInfo.fromRide(const {});
    expect(i.freeSeconds, 180);
    expect(i.perMinutePaise, 100);
    expect(i.arrivedAt, isNull);
  });
}

class _Capture implements HttpClientAdapter {
  _Capture(this.on);
  final void Function(Object?) on;
  @override
  void close({bool force = false}) {}
  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<List<int>>? s, Future<void>? c) async {
    on(o.data);
    return ResponseBody.fromString(jsonEncode({}), 200, headers: {
      Headers.contentTypeHeader: ['application/json'],
    });
  }
}
