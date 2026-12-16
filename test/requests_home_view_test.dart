// ignore_for_file: depend_on_referenced_packages
// Requests home states: offline, online, Shakthi-only, active ride, blocked KYC / dues.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformViewCreatedCallback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' show GoogleMap;
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pilot/core/config/bootstrap_models.dart';
import 'package:pilot/core/config/bootstrap_provider.dart';
import 'package:pilot/core/network/api_client.dart';
import 'package:pilot/core/storage/secure_store.dart';
import 'package:pilot/core/widgets/prila_bottom_nav.dart';
import 'package:pilot/features/home/presentation/pilot_home_shell.dart';
import 'package:pilot/features/home/presentation/requests_home_view.dart';
import 'package:pilot/features/rides/application/pilot_ride_session.dart';
import 'package:pilot/l10n/app_localizations.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter({
    this.kyc = 'approved',
    this.shakthi = true,
    this.shakthiOnly = false,
    this.duesLimit = false,
    this.rejectedDocs = const [],
  });
  final String kyc;
  final bool shakthi;
  final bool shakthiOnly;
  final bool duesLimit;
  final List<String> rejectedDocs;

  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? r,
    Future<void>? c,
  ) async {
    final Object data;
    if (o.path.endsWith('/pilot/kyc')) {
      data = {
        'status': kyc,
        'kycStatus': kyc,
        'rejectedDocs': rejectedDocs,
        'shakthi': {
          'eligible': shakthi,
          'onlyMode': shakthiOnly,
          'allowDaytimeParcels': false,
          'safetyPaused': false,
        },
      };
    } else if (o.path.endsWith('/pilot/earnings')) {
      data = {'netPaise': 124000, 'trips': 14};
    } else if (o.path.endsWith('/pilot/wallet')) {
      data = {
        'balancePaise': 1000,
        'duesPaise': 12000,
        if (duesLimit) 'duesLimitPaise': 10000,
      };
    } else {
      data = <String, dynamic>{};
    }
    return ResponseBody.fromString(
      jsonEncode({'ok': true, 'data': data}),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _Store extends SecureStore {
  @override
  Future<void> write(String key, String value) async {}
  @override
  Future<String?> read(String key) async =>
      key == SecureStore.accessTokenKey ? 'tok' : null;
  @override
  Future<void> delete(String key) async {}
}

class _Bootstrap extends BootstrapController {
  _Bootstrap(super.ref) {
    state = AsyncValue.data(
      BootstrapConfig.fromJson({
        'version': 1,
        'maintenance': {'enabled': false, 'message': ''},
        'update': {'mode': 'none'},
        'flags': <String, dynamic>{},
        'languages': ['en'],
        'city': {'name': 'Hyderabad', 'services': <dynamic>[]},
        'topics': {'city': 'city_hyderabad_pilot'},
        'matchingHints': {'acceptTimeoutSec': 15},
        'support': {'phone': '+918000000000'},
      }),
    );
  }
  @override
  Future<void> refresh() async {}
}

class _Offer extends PilotOfferController {
  _Offer(super.ref, Map<String, dynamic>? ride) {
    state = AsyncValue.data(ride);
  }
  @override
  void startPolling() {}
  @override
  Future<void> refresh() async {}
}

Future<void> _pump(
  WidgetTester tester, {
  bool online = false,
  Map<String, dynamic>? ride,
  _Adapter? adapter,
}) async {
  tester.view.physicalSize = const Size(390 * 2, 844 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.prila.test'))
    ..httpClientAdapter = adapter ?? _Adapter();
  dio.interceptors.add(
    InterceptorsWrapper(
      onResponse: (r, h) {
        final d = r.data;
        if (d is Map && d.containsKey('data')) r.data = d['data'];
        h.next(r);
      },
    ),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        dioProvider.overrideWithValue(dio),
        secureStoreProvider.overrideWithValue(_Store()),
        bootstrapProvider.overrideWith((ref) => _Bootstrap(ref)),
        pilotOnlineProvider.overrideWith((ref) => online),
        pilotOfferProvider.overrideWith((ref) => _Offer(ref, ride)),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const PilotHomeShell(),
      ),
    ),
  );
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  setUpAll(() {
    GoogleMapsFlutterPlatform.instance = _NoMaps();
    PackageInfo.setMockInitialValues(
      appName: 'Prila Pilot',
      packageName: 'com.prila.pilot',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  testWidgets(
    'offline: map-free home with status card, stats and offline prompt; vehicle card + footer; no DND / wallet',
    (tester) async {
      await _pump(tester);
      expect(find.byType(GoogleMap), findsNothing);
      expect(find.text('GO'), findsNothing);
      expect(find.text('PILOT'), findsOneWidget);
      expect(find.text("You're Offline"), findsOneWidget);
      expect(find.text('Go online to receive ride requests'), findsOneWidget);
      expect(find.text("Today's Earnings"), findsOneWidget);
      expect(find.text('₹1240'), findsOneWidget);
      expect(find.text('Completed Trips'), findsOneWidget);
      expect(find.text('14'), findsOneWidget);
      expect(find.text('Your vehicle'), findsOneWidget);
      expect(find.text('Allow Do Not Disturb override'), findsNothing);
      // Only the bottom-nav tab remains; no Wallet row / card on home.
      expect(
        find.descendant(
          of: find.byType(RequestsHomeView),
          matching: find.text('Wallet'),
        ),
        findsNothing,
      );
      expect(find.text('Prila Pilot · v1.0.0'), findsOneWidget);
      expect(find.textContaining('Cash dues ₹'), findsNothing);
      expect(find.text('Shakthi-Only Mode'), findsOneWidget);
      expect(find.text('SOS'), findsNothing);
      expect(find.text('Cash dues limit reached'), findsNothing);
      expect(find.byType(PrilaBottomNav), findsOneWidget);
      await _dispose(tester);
    },
  );

  testWidgets('status switch goes Online and back; 4 bottom tabs', (
    tester,
  ) async {
    await _pump(tester);
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);
    await _dispose(tester);

    await _pump(tester, online: true);
    expect(find.text("You're Online"), findsOneWidget);
    expect(find.text('Waiting for nearby requests'), findsOneWidget);
    expect(find.text('Go online to receive ride requests'), findsNothing);
    expect(find.text('Allow Do Not Disturb override'), findsNothing);
    expect(find.text('Shakthi-Only Mode'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isTrue);
    final nav = tester.widget<PrilaBottomNav>(find.byType(PrilaBottomNav));
    expect(nav.labels, ['Requests', 'Earnings', 'Reviews', 'Wallet']);
    await _dispose(tester);
  });

  testWidgets(
    'Shakthi-only on reveals the daytime-parcels switch; non-eligible pilots see no card',
    (tester) async {
      await _pump(tester, adapter: _Adapter(shakthiOnly: true));
      expect(find.text('Shakthi-Only Mode'), findsOneWidget);
      expect(find.byType(Switch), findsNWidgets(3));
      await _dispose(tester);

      await _pump(tester, adapter: _Adapter(shakthi: false));
      expect(find.text('Shakthi-Only Mode'), findsNothing);
      expect(find.byType(Switch), findsOneWidget);
      await _dispose(tester);
    },
  );

  testWidgets(
    'online with an offer: inline order card with Skip and Accept Ride',
    (tester) async {
      await _pump(
        tester,
        online: true,
        ride: {
          'id': 'o1',
          'status': 'searching',
          'serviceType': 'bike',
          'paymentMethod': 'cash',
          'fareTotalPaise': 4425,
          'distanceM': 5200,
          'pickup': {'name': 'Hitech City', 'lat': 17.44, 'lng': 78.38},
          'drop': {'name': 'Charminar', 'lat': 17.36, 'lng': 78.47},
        },
      );
      expect(find.byKey(const Key('order_card')), findsOneWidget);
      expect(find.text('Accept Ride'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Waiting for nearby requests'), findsNothing);
      // Header, status card, stats and bottom nav stay on screen around the card.
      expect(find.text("You're Online"), findsOneWidget);
      expect(find.text("Today's Earnings"), findsOneWidget);
      expect(find.byType(PrilaBottomNav), findsOneWidget);
      await _dispose(tester);
    },
  );

  testWidgets('active ride: card with status and Resume CTA', (tester) async {
    await _pump(
      tester,
      online: true,
      ride: {'id': 'r1', 'status': 'pilot_arriving'},
    );
    expect(find.text('ACTIVE RIDE', findRichText: true), findsOneWidget);
    expect(find.text('Heading to pickup'), findsOneWidget);
    expect(find.text('Resume trip →'), findsOneWidget);
    expect(find.byType(PrilaBottomNav), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets(
    'rejected KYC: action-needed alert row and the switch is disabled until resubmitted',
    (tester) async {
      await _pump(
        tester,
        adapter: _Adapter(kyc: 'rejected', rejectedDocs: ['dl']),
      );
      expect(
        find.text('KYC action needed · Tap to re-upload rejected document'),
        findsOneWidget,
      );
      expect(
        tester.widget<Switch>(find.byType(Switch).first).onChanged,
        isNull,
      );
      final alertBox = tester.widget<Container>(
        find
            .ancestor(
              of: find.text(
                'KYC action needed · Tap to re-upload rejected document',
              ),
              matching: find.byType(Container),
            )
            .first,
      );
      final border = (alertBox.decoration! as BoxDecoration).border! as Border;
      expect(border.top.width, 1);
      expect(
        border.top.color,
        Theme.of(tester.element(find.byType(Switch).first)).colorScheme.error,
      );
      await _dispose(tester);

      // Resubmitted (pending, no flagged docs): no re-upload alert and the switch works again.
      await _pump(tester, adapter: _Adapter(kyc: 'pending'));
      // The vehicle card pill shows the pending status; the home alert is gone.
      expect(find.text('KYC in review'), findsOneWidget);
      expect(
        find.text('KYC action needed · Tap to re-upload rejected document'),
        findsNothing,
      );
      expect(
        tester.widget<Switch>(find.byType(Switch).first).onChanged,
        isNotNull,
      );
      await _dispose(tester);
    },
  );

  testWidgets('blocked strip: cash dues over the limit', (tester) async {
    await _pump(tester, adapter: _Adapter(duesLimit: true));
    expect(find.text('Cash dues limit reached'), findsOneWidget);
    await _dispose(tester);

    // Dues present but no server limit: nothing is blocked.
    await _pump(tester);
    expect(find.text('Cash dues limit reached'), findsNothing);
    await _dispose(tester);
  });

  test('duesLimitReached reads only what the server sends', () {
    expect(duesLimitReached(null), isFalse);
    expect(duesLimitReached({'duesPaise': 99999}), isFalse);
    expect(
      duesLimitReached({'duesPaise': 5000, 'duesLimitPaise': 10000}),
      isFalse,
    );
    expect(
      duesLimitReached({'duesPaise': 10000, 'duesLimitPaise': 10000}),
      isTrue,
    );
    expect(duesLimitReached({'duesBlocked': true}), isTrue);
  });
}

/// Google Maps has no native view in tests: a plain box stands in.
class _NoMaps extends MethodChannelGoogleMapsFlutter {
  @override
  Future<void> init(int mapId) async {}
  @override
  Future<void> updateMapConfiguration(
    MapConfiguration c, {
    required int mapId,
  }) async {}
  @override
  Future<void> updateMarkers(MarkerUpdates u, {required int mapId}) async {}
  @override
  Future<void> setMapStyle(String? s, {required int mapId}) async {}
  @override
  Future<void> animateCamera(CameraUpdate u, {required int mapId}) async {}
  @override
  Future<void> moveCamera(CameraUpdate u, {required int mapId}) async {}
  @override
  Widget buildViewWithConfiguration(
    int creationId,
    PlatformViewCreatedCallback onPlatformViewCreated, {
    required MapWidgetConfiguration widgetConfiguration,
    MapConfiguration mapConfiguration = const MapConfiguration(),
    MapObjects mapObjects = const MapObjects(),
  }) => const SizedBox.expand();
}
