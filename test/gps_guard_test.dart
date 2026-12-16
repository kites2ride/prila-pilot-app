import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pilot/core/notifications/pilot_gps_alert_service.dart';
import 'package:pilot/features/location/gps_watchdog.dart';
import 'package:pilot/features/location/location_gateway.dart';
import 'package:pilot/features/location/location_update_strategy.dart';
import 'package:pilot/features/rides/data/ride_repository.dart';

class _Repo extends Mock implements PilotRideRepository {}

class _Alerts implements GpsAlerts {
  final log = <String>[];
  @override
  Future<void> show(GpsAlertKind kind) async => log.add(kind.name);
  @override
  Future<void> clear() async => log.add('clear');
}

class _Gateway implements LocationGateway {
  bool gps = true;
  bool permission = true;
  int currentCalls = 0;
  bool failFix = false;
  int settingsOpened = 0;
  final status = StreamController<bool>.broadcast();
  final positions = StreamController<Position>.broadcast();

  @override
  Future<bool> isServiceEnabled() async => gps;
  @override
  Future<bool> hasPermission() async => permission;
  @override
  Stream<bool> serviceEnabledStream() => status.stream;
  @override
  Stream<Position> positionStream(LocationSettings settings) => positions.stream;
  @override
  Future<Position> currentPosition(LocationSettings settings) async {
    currentCalls++;
    if (failFix) throw TimeoutException('no fix');
    return _pos();
  }

  @override
  Future<bool> openLocationSettings() async {
    settingsOpened++;
    return true;
  }
}

Position _pos() => Position(
      latitude: 18.0,
      longitude: 79.0,
      timestamp: DateTime.now(),
      accuracy: 5,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );

void main() {
  group('GpsWatchdog', () {
    late _Alerts alerts;
    late bool online;
    late bool ride;
    late int offlineCalls;
    late GpsWatchdog dog;

    setUp(() {
      alerts = _Alerts();
      online = true;
      ride = false;
      offlineCalls = 0;
      dog = GpsWatchdog(
        alerts: alerts,
        isOnline: () => online,
        hasActiveRide: () => ride,
        goOffline: () async {
          offlineCalls++;
          online = false;
        },
      );
    });

    testWidgets('GPS off while Online & idle warns, then goes Offline after 45s', (t) async {
      dog.onGpsDisabled();
      expect(alerts.log, ['graceWarning']);
      expect(dog.warning.value, GpsWarning.graceOnline);
      await t.pump(const Duration(seconds: 44));
      expect(offlineCalls, 0);
      await t.pump(const Duration(seconds: 2));
      expect(offlineCalls, 1);
      expect(alerts.log, ['graceWarning', 'autoOffline']);
      expect(dog.warning.value, GpsWarning.none);
    });

    testWidgets('GPS back before 45s cancels auto-offline and clears the notification', (t) async {
      dog.onGpsDisabled();
      await t.pump(const Duration(seconds: 20));
      dog.onGpsEnabled();
      await t.pump(const Duration(seconds: 60));
      expect(offlineCalls, 0);
      expect(alerts.log, ['graceWarning', 'clear']);
      expect(dog.warning.value, GpsWarning.none);
    });

    testWidgets('GPS off during an active ride warns but never goes Offline', (t) async {
      ride = true;
      dog.onGpsDisabled();
      await t.pump(const Duration(seconds: 120));
      expect(offlineCalls, 0);
      expect(alerts.log, ['activeRide']);
      expect(dog.warning.value, GpsWarning.activeRide);
      dog.onGpsEnabled();
      expect(dog.warning.value, GpsWarning.none);
    });

    testWidgets('Offline & idle stays silent', (t) async {
      online = false;
      dog.onGpsDisabled();
      dog.onPermissionLost();
      await t.pump(const Duration(seconds: 60));
      expect(alerts.log, isEmpty);
      expect(offlineCalls, 0);
    });

    testWidgets('permission lost while Online & idle goes Offline at once', (t) async {
      dog.onPermissionLost();
      await t.pump();
      expect(offlineCalls, 1);
      expect(alerts.log, ['autoOffline']);
    });
  });

  group('LocationUpdateStrategy', () {
    late _Repo repo;
    late _Gateway gw;
    late DateTime clock;
    late List<String> events;
    late LocationUpdateStrategy strategy;
    // Own counter: mocktail's verify() only counts calls it has not already verified, so calling a
    // verify-based helper twice in one test returns the *new* calls, not the running total.
    var sendCount = 0;

    setUp(() {
      sendCount = 0;
      repo = _Repo();
      when(() => repo.updateLocation(
            lat: any(named: 'lat'),
            lng: any(named: 'lng'),
            headingDeg: any(named: 'headingDeg'),
            speedMps: any(named: 'speedMps'),
          )).thenAnswer((_) async {
        sendCount++;
      });
      gw = _Gateway();
      clock = DateTime(2026, 1, 1, 12);
      events = [];
      strategy = LocationUpdateStrategy(
        repo,
        gateway: gw,
        now: () => clock,
        onGpsDisabled: () => events.add('off'),
        onGpsEnabled: () => events.add('on'),
        onPermissionLost: () => events.add('perm'),
      );
    });

    tearDown(() => strategy.stop());

    int sends() => sendCount;

    // The strategy's heartbeat is a periodic timer: stop it inside the test, or the test binding keeps
    // ticking it at the end of the test and never finishes.
    Future<void> settle(WidgetTester t) async {
      // GPS callbacks fire after the position stream is cancelled; that completes on the real event loop,
      // which pump() alone never gives, so let a little real time pass.
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await t.pump();
    }

    testWidgets('GPS off pauses _beat: no fix request, no re-send, settings never opened', (t) async {
      await t.runAsync(strategy.start);
      gw.positions.add(_pos());
      await t.pump();
      expect(sends(), 1);

      gw.gps = false;
      gw.status.add(false);
      await settle(t);
      expect(events, ['off']);
      expect(strategy.paused, isTrue);

      clock = clock.add(const Duration(seconds: 10));
      await t.runAsync(strategy.beat);
      expect(gw.currentCalls, 0);
      expect(sends(), 1);
      expect(gw.settingsOpened, 0);

      gw.gps = true;
      gw.status.add(true);
      await settle(t);
      expect(events, ['off', 'on']);
      expect(strategy.paused, isFalse);
      await t.runAsync(strategy.stop);
    });

    testWidgets('a cached fix older than the freshness cap is not re-sent', (t) async {
      await t.runAsync(strategy.start);
      gw.positions.add(_pos());
      await t.pump();
      expect(sends(), 1);

      // OS gives no fresh fix any more (refresh fails). Within the cap the cached fix is re-sent...
      gw.failFix = true;
      clock = clock.add(const Duration(seconds: 30));
      await t.runAsync(strategy.beat);
      expect(sends(), 2);

      // ...past the cap it is not, so the server never sees a frozen location as live.
      clock = clock.add(const Duration(seconds: 20));
      await t.runAsync(strategy.beat);
      expect(sends(), 2);
      await t.runAsync(strategy.stop);
    });

    testWidgets('permission revoked is noticed by the heartbeat', (t) async {
      await t.runAsync(strategy.start);
      gw.positions.add(_pos());
      await t.pump();
      gw.permission = false;
      clock = clock.add(const Duration(seconds: 5));
      await t.runAsync(strategy.beat);
      expect(events, ['perm']);
      expect(strategy.paused, isTrue);
      await t.runAsync(strategy.stop);
    });
  });
}
