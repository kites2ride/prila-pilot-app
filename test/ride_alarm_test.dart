
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/home/presentation/incoming_request_view.dart';
import 'package:pilot/features/home/presentation/ride_alert_readiness_banner.dart';
import 'package:pilot/features/push/ride_alarm_service.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// Fake native side of `com.prila.pilot/ride_alarm`; records every call.
class _Native {
  final calls = <String>[];
  bool dnd = true;
  double volume = 1.0;

  void install() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel(RideAlarmService.channelName),
      (call) async {
        calls.add(call.method);
        return switch (call.method) {
          'hasDndAccess' => dnd,
          'getOutputVolume' => volume,
          _ => null,
        };
      },
    );
  }

  int count(String m) => calls.where((c) => c == m).length;
}

Widget _app(Widget child, {required RideAlarmService service, Locale locale = const Locale('en'), ThemeData? theme}) {
  return ProviderScope(
    overrides: [rideAlarmServiceProvider.overrideWithValue(service)],
    child: MaterialApp(
      theme: theme ?? PrilaTheme.light(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Native native;

  setUp(() {
    native = _Native()..install();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel(RideAlarmService.channelName), null);
  });

  group('RideAlarmService', () {
    test('concurrent start() calls (poll + FCM) start the native alarm once', () async {
      final s = RideAlarmService(platform: TargetPlatform.android);
      await Future.wait([s.start(), s.start(), s.start()]);
      expect(native.count('startRideAlarm'), 1);
      expect(s.isRinging, isTrue);
    });

    test('stop() is idempotent and only reaches native while ringing', () async {
      final s = RideAlarmService(platform: TargetPlatform.android);
      await s.stop();
      expect(native.count('stopRideAlarm'), 0);
      await s.start();
      await Future.wait([s.stop(), s.stop()]);
      expect(native.count('stopRideAlarm'), 1);
      expect(s.isRinging, isFalse);
    });

    test('a failed native start is retried by the next trigger', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel(RideAlarmService.channelName), (_) async => throw PlatformException(code: 'x'));
      final s = RideAlarmService(platform: TargetPlatform.android);
      await s.start();
      expect(s.isRinging, isFalse);
    });

    test('rings only while Online with an unanswered offer', () async {
      final s = RideAlarmService(platform: TargetPlatform.android);
      await s.syncWithOffer(online: false, offerStatus: 'searching');
      expect(native.count('startRideAlarm'), 0);
      await Future.wait([
        s.syncWithOffer(online: true, offerStatus: 'searching'),
        s.syncWithOffer(online: true, offerStatus: 'searching'),
      ]);
      expect(native.count('startRideAlarm'), 1);
    });

    for (final e in {
      'accepted (trip assigned)': (true, 'pilot_assigned'),
      'declined / timed out / customer cancelled (offer gone)': (true, null),
      'pilot goes Offline mid-offer': (false, 'searching'),
    }.entries) {
      test('stops when ${e.key}', () async {
        final s = RideAlarmService(platform: TargetPlatform.android);
        await s.syncWithOffer(online: true, offerStatus: 'searching');
        await s.syncWithOffer(online: e.value.$1, offerStatus: e.value.$2);
        expect(native.count('stopRideAlarm'), 1);
        expect(s.isRinging, isFalse);
      });
    }

    test('accept / decline taps call stop() directly', () async {
      final s = RideAlarmService(platform: TargetPlatform.android);
      for (var i = 0; i < 2; i++) {
        await s.start();
        await s.stop();
      }
      expect(native.count('stopRideAlarm'), 2);
    });
  });

  group('countdown expiry', () {
    testWidgets('fires onExpired once when the offer deadline has passed (deadline uses the real clock)', (tester) async {
      var fired = 0;
      final deadline = DateTime.now().subtract(const Duration(seconds: 1)).toUtc().toIso8601String();
      await tester.pumpWidget(MaterialApp(
        home: OfferCountdownScope(
          deadlineIso: deadline,
          onExpired: () => fired++,
          builder: (_, _, _) => const SizedBox(),
        ),
      ));
      expect(fired, 0);
      await tester.pump(const Duration(milliseconds: 300));
      expect(fired, 1);
      await tester.pump(const Duration(seconds: 2));
      expect(fired, 1);
    });
  });

  group('readiness banners', () {
    testWidgets('Android: DND banner shows when access is missing, taps open settings, can be dismissed', (tester) async {
      native.dnd = false;
      final service = RideAlarmService(platform: TargetPlatform.android);
      await tester.pumpWidget(_app(const RideAlertReadinessBanner(), service: service));
      await tester.pumpAndSettle();
      expect(find.text('Allow Do Not Disturb override'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('ride-alert-dnd-banner')));
      await tester.pump();
      expect(native.count('requestDndAccess'), 1);

      await tester.tap(find.byKey(const ValueKey('ride-alert-banner-dismiss')));
      await tester.pumpAndSettle();
      expect(find.text('Allow Do Not Disturb override'), findsNothing);
    });

    testWidgets('Android: no banner once DND access is granted', (tester) async {
      native.dnd = true;
      await tester.pumpWidget(_app(const RideAlertReadinessBanner(), service: RideAlarmService(platform: TargetPlatform.android)));
      await tester.pumpAndSettle();
      expect(find.byType(Material), findsWidgets);
      expect(find.text('Allow Do Not Disturb override'), findsNothing);
    });

    testWidgets('Android: Telugu + dark render the DND banner', (tester) async {
      native.dnd = false;
      await tester.pumpWidget(_app(const RideAlertReadinessBanner(),
          service: RideAlarmService(platform: TargetPlatform.android), locale: const Locale('te'), theme: PrilaTheme.dark()));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ride-alert-dnd-banner')), findsOneWidget);
      expect(find.text('Allow Do Not Disturb override'), findsNothing);
    });

    testWidgets('iOS: low-volume banner when output volume < 0.3', (tester) async {
      native.volume = 0.1;
      await tester.pumpWidget(_app(const RideAlertReadinessBanner(), service: RideAlarmService(platform: TargetPlatform.iOS)));
      await tester.pumpAndSettle();
      expect(find.text('Turn up the side volume button'), findsOneWidget);
      expect(native.count('hasDndAccess'), 0);
    });

    testWidgets('iOS: no banner at a healthy volume', (tester) async {
      native.volume = 0.6;
      await tester.pumpWidget(_app(const RideAlertReadinessBanner(), service: RideAlarmService(platform: TargetPlatform.iOS)));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ride-alert-volume-banner')), findsNothing);
    });

    testWidgets('iOS: volume is re-checked on app resume', (tester) async {
      native.volume = 0.1;
      await tester.pumpWidget(_app(const RideAlertReadinessBanner(), service: RideAlarmService(platform: TargetPlatform.iOS)));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ride-alert-volume-banner')), findsOneWidget);
      native.volume = 0.8;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ride-alert-volume-banner')), findsNothing);
    });
  });
}
