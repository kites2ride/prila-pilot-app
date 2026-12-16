// ignore_for_file: depend_on_referenced_packages
// Requests home states: offline, online, Shakthi-only, active ride, blocked KYC / dues, earnings pill.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformViewCreatedCallback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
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
  _Adapter({this.kyc = 'approved', this.shakthi = true, this.shakthiOnly = false, this.duesLimit = false, this.rejectedDocs = const []});
  final String kyc;
  final bool shakthi;
  final bool shakthiOnly;
  final bool duesLimit;
  final List<String> rejectedDocs;

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? r, Future<void>? c) async {
    final Object data;
    if (o.path.endsWith('/pilot/kyc')) {
      data = {
        'status': kyc,
        'kycStatus': kyc,
        'rejectedDocs': rejectedDocs,
        'shakthi': {'eligible': shakthi, 'onlyMode': shakthiOnly, 'allowDaytimeParcels': false, 'safetyPaused': false},
      };
    } else if (o.path.endsWith('/pilot/earnings')) {
      data = {'netPaise': 124000, 'trips': 14};
    } else if (o.path.endsWith('/pilot/wallet')) {
      data = {'balancePaise': 1000, 'duesPaise': 12000, if (duesLimit) 'duesLimitPaise': 10000};
    } else {
      data = <String, dynamic>{};
    }
    return ResponseBody.fromString(jsonEncode({'ok': true, 'data': data}), 200,
        headers: {Headers.contentTypeHeader: ['application/json']});
  }
  @override
  void close({bool force = false}) {}
}

class _Store extends SecureStore {
  @override
  Future<void> write(String key, String value) async {}
  @override
  Future<String?> read(String key) async => key == SecureStore.accessTokenKey ? 'tok' : null;
  @override
  Future<void> delete(String key) async {}
}

class _Bootstrap extends BootstrapController {
  _Bootstrap(super.ref) {
    state = AsyncValue.data(BootstrapConfig.fromJson({
      'version': 1,
      'maintenance': {'enabled': false, 'message': ''},
      'update': {'mode': 'none'},
      'flags': <String, dynamic>{},
      'languages': ['en'],
      'city': {'name': 'Hyderabad', 'services': <dynamic>[]},
      'topics': {'city': 'city_hyderabad_pilot'},
      'matchingHints': {'acceptTimeoutSec': 15},
      'support': {'phone': '+918000000000'},
    }));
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
  final dio = Dio(BaseOptions(baseUrl: 'https://api.prila.test'))..httpClientAdapter = adapter ?? _Adapter();
  dio.interceptors.add(InterceptorsWrapper(onResponse: (r, h) {
    final d = r.data;
    if (d is Map && d.containsKey('data')) r.data = d['data'];
    h.next(r);
  }));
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
  setUpAll(() => GoogleMapsFlutterPlatform.instance = _NoMaps());

  testWidgets('offline: duty card, Shakthi row, earnings pill; no SOS, no readiness/footer cards', (tester) async {
    await _pump(tester);
    expect(find.text('OFF DUTY'), findsOneWidget);
    expect(find.text('GO'), findsOneWidget);
    expect(find.text("You're Offline"), findsOneWidget);
    expect(find.text('Go online to receive ride requests'), findsOneWidget);
    expect(find.text('Shakthi-Only Mode'), findsOneWidget);
    expect(find.text('Today · ₹1,240 · 14 trips'), findsOneWidget);
    expect(find.text('SOS'), findsNothing);
    expect(find.text('ACTIVE RIDE', findRichText: true), findsNothing);
    expect(find.text('Your vehicle'), findsNothing);
    expect(find.text('Complete KYC'), findsNothing);
    expect(find.text('Cash dues limit reached'), findsNothing);
    await _dispose(tester);
  });

  testWidgets('online: green duty card, SOS and recenter controls', (tester) async {
    await _pump(tester, online: true);
    expect(find.text('ON DUTY'), findsOneWidget);
    expect(find.text("You're online · Finding trips"), findsOneWidget);
    expect(find.text('GO'), findsNothing);
    expect(find.text('Shakthi-Only Mode'), findsNothing);
    expect(find.text('SOS'), findsOneWidget);
    for (final label in ['SOS', 'Recenter map']) {
      final tap = find.descendant(
        of: find.byWidgetPredicate((w) => w is Semantics && w.properties.label == label),
        matching: find.byType(InkWell),
      );
      expect(tap, findsOneWidget, reason: label);
      final size = tester.getSize(tap);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
    await _dispose(tester);
  });

  testWidgets('Shakthi-only on reveals the daytime-parcels switch; non-eligible pilots see no row', (tester) async {
    await _pump(tester, adapter: _Adapter(shakthiOnly: true));
    expect(find.text('Shakthi-Only Mode'), findsOneWidget);
    expect(find.byType(Switch), findsNWidgets(2));
    await _dispose(tester);

    await _pump(tester, adapter: _Adapter(shakthi: false));
    expect(find.text('Shakthi-Only Mode'), findsNothing);
    expect(find.byType(Switch), findsNothing);
    await _dispose(tester);
  });

  testWidgets('active ride: banner with status and Resume CTA, SOS shown', (tester) async {
    await _pump(tester, ride: {'id': 'r1', 'status': 'pilot_arriving'});
    expect(find.text('ACTIVE RIDE · Heading to pickup'), findsOneWidget);
    expect(find.text('Resume trip →'), findsOneWidget);
    expect(find.text('SOS'), findsOneWidget);
    expect(find.byType(PrilaBottomNav), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('rejected KYC: action-needed alert row and GO disabled until resubmitted', (tester) async {
    await _pump(tester, adapter: _Adapter(kyc: 'rejected', rejectedDocs: ['dl']));
    expect(find.text('KYC action needed · Tap to re-upload rejected document'), findsOneWidget);
    final go = tester.widget<InkWell>(find.ancestor(of: find.text('GO'), matching: find.byType(InkWell)).first);
    expect(go.onTap, isNull);
    await _dispose(tester);

    // Resubmitted (pending, no flagged docs): the plain in-review strip, not the re-upload alert.
    await _pump(tester, adapter: _Adapter(kyc: 'pending'));
    expect(find.text('KYC action needed · Tap to re-upload rejected document'), findsNothing);
    expect(find.text('KYC in review'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('blocked strips: KYC not approved, and cash dues over the limit', (tester) async {
    await _pump(tester, adapter: _Adapter(kyc: 'not_started'));
    expect(find.text('Complete KYC'), findsOneWidget);
    await _dispose(tester);

    await _pump(tester, adapter: _Adapter(duesLimit: true));
    expect(find.text('Cash dues limit reached'), findsOneWidget);
    expect(find.text('Complete KYC'), findsNothing);
    await _dispose(tester);

    // Dues present but no server limit: nothing is blocked.
    await _pump(tester);
    expect(find.text('Cash dues limit reached'), findsNothing);
    await _dispose(tester);
  });

  test('duesLimitReached reads only what the server sends', () {
    expect(duesLimitReached(null), isFalse);
    expect(duesLimitReached({'duesPaise': 99999}), isFalse);
    expect(duesLimitReached({'duesPaise': 5000, 'duesLimitPaise': 10000}), isFalse);
    expect(duesLimitReached({'duesPaise': 10000, 'duesLimitPaise': 10000}), isTrue);
    expect(duesLimitReached({'duesBlocked': true}), isTrue);
  });

  testWidgets('earnings pill switches to the Earnings tab', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Today · ₹1,240 · 14 trips'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<PrilaBottomNav>(find.byType(PrilaBottomNav)).index, 1);
    await _dispose(tester);
  });
}

/// Google Maps has no native view in tests: a plain box stands in.
class _NoMaps extends MethodChannelGoogleMapsFlutter {
  @override
  Future<void> init(int mapId) async {}
  @override
  Future<void> updateMapConfiguration(MapConfiguration c, {required int mapId}) async {}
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
