// Renders every major pilot screen to a PNG so layout, contrast and Telugu wrapping can be
// reviewed by eye. Output: test/screen_previews/<locale>_<theme>/<NN>_<screen>.png (git-ignored).
//
//   flutter test test/screen_previews_test.dart
//   flutter test --update-goldens test/screen_previews_test.dart   (same result)
//
// The PNGs are written directly (not compared), so this test never fails for a missing/changed
// image on a clean checkout. It fails only when a screen throws (overflow, build error).
// ignore_for_file: depend_on_referenced_packages
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:pilot/core/config/bootstrap_models.dart';
import 'package:pilot/core/config/bootstrap_provider.dart';
import 'package:pilot/core/locale/locale_controller.dart';
import 'package:pilot/core/network/api_client.dart';
import 'package:pilot/core/storage/secure_store.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/account/presentation/pilot_account_page.dart';
import 'package:pilot/features/auth/presentation/otp_page.dart';
import 'package:pilot/features/auth/presentation/phone_login_page.dart';
import 'package:pilot/features/gates/presentation/maintenance_page.dart';
import 'package:pilot/features/gates/presentation/update_page.dart';
import 'package:pilot/features/home/presentation/order_card.dart';
import 'package:pilot/features/home/presentation/pilot_home_shell.dart';
import 'package:pilot/features/kyc/presentation/doc_capture_page.dart';
import 'package:pilot/features/kyc/presentation/kyc_page.dart';
import 'package:pilot/features/kyc/presentation/kyc_review_page.dart';
import 'package:pilot/features/kyc/presentation/payout_page.dart';
import 'package:pilot/features/kyc/presentation/rules_page.dart';
import 'package:pilot/features/money/presentation/earnings_tab.dart';
import 'package:pilot/features/money/presentation/reviews_tab.dart';
import 'package:pilot/features/money/presentation/wallet_page.dart';
import 'package:pilot/features/onboarding/presentation/details_page.dart';
import 'package:pilot/features/onboarding/presentation/language_page.dart';
import 'package:pilot/features/onboarding/presentation/permissions_page.dart';
import 'package:pilot/features/rides/application/pilot_ride_session.dart';
import 'package:pilot/features/rides/data/navigation_launcher.dart';
import 'package:pilot/features/rides/presentation/active_ride_page.dart';
import 'package:pilot/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ───────────────────────── realistic Hyderabad data ─────────────────────────

Map<String, dynamic> _ride(String status, {String service = 'bike', String? deadline}) => {
  'id': 'ride-1',
  'status': status,
  'serviceType': service,
  'paymentMethod': 'cash',
  'fareTotalPaise': 8500,
  'pilotNetPaise': 7200,
  'distanceM': 6400,
  'durationSec': 1080,
  'acceptDeadlineAt': ?deadline,
  'rider': {'name': 'Ananya Rao'},
  'fare': {'totalPaise': 8500, 'discountPaise': 5000, 'coupon': 'WELCOME50'},
  'pickup': {
    'name': 'Hitech City Metro Station',
    'address': '693V+VRX Hitech City Metro Station, Madhapur, Hyderabad, Telangana 500081',
    'location': {'type': 'Point', 'coordinates': [78.3772, 17.4435]},
  },
  'drop': {
    'name': 'Charminar',
    'address': 'Char Minar Rd, Ghansi Bazaar, Hyderabad, Telangana 500002',
    'location': {'type': 'Point', 'coordinates': [78.4747, 17.3616]},
  },
  'timeline': [
    {'to': 'pilot_arrived', 'at': DateTime.now().subtract(const Duration(minutes: 2)).toIso8601String()},
  ],
};

Map<String, dynamic> _kyc({String status = 'not_started', bool shakthi = true, bool shakthiOnly = false}) => {
  'status': status,
  'name': 'Sravani Reddy',
  'vehicleType': 'bike',
  'vehicleNumber': 'TS09EA4821',
  'canSubmit': true,
  'payoutSet': true,
  'profile': {
    'language': 'en',
    'citySlug': 'hyderabad',
    'vehicleType': 'bike',
    'name': 'Sravani Reddy',
    'dob': '1996-04-12',
    'gender': 'female',
    'complete': true,
  },
  'shakthi': {'eligible': shakthi, 'onlyMode': shakthiOnly, 'allowDaytimeParcels': false, 'safetyPaused': false},
  'documents': [
    {'id': 'dl', 'label': 'Driving Licence', 'required': true, 'sides': 2, 'camera': 'document', 'hint': 'Both sides, flat and in good light', 'state': 'approved', 'uploaded': true, 'fields': [
      {'key': 'number', 'label': 'Licence number', 'type': 'text', 'required': true},
      {'key': 'expiry', 'label': 'Valid until', 'type': 'date', 'required': true},
    ]},
    {'id': 'rc', 'label': 'Vehicle RC', 'required': true, 'sides': 2, 'camera': 'document', 'hint': 'Registration certificate', 'state': 'in_review', 'uploaded': true},
    {'id': 'id', 'label': 'Aadhaar card', 'required': true, 'sides': 2, 'camera': 'document', 'hint': 'Front and back', 'state': 'action_needed', 'uploaded': true, 'rejectReason': 'Photo is blurry'},
    {'id': 'selfie', 'label': 'Selfie', 'required': true, 'sides': 1, 'camera': 'selfie', 'hint': 'Face the camera', 'state': 'pending', 'uploaded': false},
    {'id': 'vehicle', 'label': 'Bike photo', 'required': false, 'sides': 1, 'camera': 'vehicle', 'hint': 'Number plate visible', 'state': 'pending', 'uploaded': false},
  ],
};

final _bootstrapJson = {
  'version': 3,
  'maintenance': {'enabled': true, 'message': 'We are upgrading Prila. Back in a few minutes.'},
  'update': {'mode': 'required', 'minBuild': 12, 'latestBuild': 14, 'storeUrl': 'https://play.google.com/store/apps/details?id=com.prila.pilot'},
  'flags': {'wallet': true, 'upi': true},
  'languages': ['en', 'te'],
  'city': {
    'name': 'Hyderabad',
    'services': [
      {'type': 'bike', 'name': 'Bike', 'order': 1},
      {'type': 'auto', 'name': 'Auto', 'order': 2},
    ],
  },
  'topics': {'city': 'city_hyderabad_pilot'},
  'matchingHints': {'acceptTimeoutSec': 15},
  'support': {'phone': '+918000000000'},
};

String _today(int back) => DateTime.now().subtract(Duration(days: back)).toIso8601String().substring(0, 10);

dynamic _route(String method, String path, Map<String, dynamic> state) {
  if (path.endsWith('/pilot/kyc')) return _kyc(status: state['kycStatus'] as String? ?? 'not_started', shakthiOnly: state['shakthiOnly'] == true);
  if (path.endsWith('/pilot/onboarding/cities')) {
    return {
      'items': [
        {'slug': 'hyderabad', 'name': 'Hyderabad', 'services': ['bike', 'auto']},
        {'slug': 'warangal', 'name': 'Warangal', 'services': ['bike', 'auto']},
      ],
    };
  }
  if (path.endsWith('/pilot/payout')) {
    return {'set': true, 'method': 'upi', 'holderName': 'Sravani Reddy', 'upiId': 'sravani@okhdfcbank'};
  }
  if (path.endsWith('/pilot/wallet')) {
    return {
      'balancePaise': 184000,
      'duesPaise': 12000,
      'lifetimeNetPaise': 4260000,
      if (state['duesLimit'] == true) 'duesLimitPaise': 10000,
    };
  }
  if (path.endsWith('/pilot/payouts')) {
    return {
      'items': [
        {'amountPaise': 150000, 'status': 'paid', 'method': 'upi'},
        {'amountPaise': 90000, 'status': 'processing', 'method': 'upi'},
      ],
    };
  }
  if (path.endsWith('/pilot/earnings')) {
    final amounts = [62000, 48000, 0, 71000, 55000, 83000, 124000];
    return {
      'netPaise': 124000,
      'trips': 14,
      'commissionPaise': 22000,
      'from': _today(6),
      'to': _today(0),
      'chart': [for (var i = 0; i < 7; i++) if (amounts[i] > 0) {'day': _today(6 - i), 'amountPaise': amounts[i]}],
      'transactions': [
        {'type': 'pilot_net', 'amountPaise': 7200, 'at': DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(), 'meta': {'cash': true}},
        {'type': 'platform_commission', 'amountPaise': 1300, 'at': DateTime.now().subtract(const Duration(hours: 1)).toIso8601String()},
        {'type': 'incentive', 'amountPaise': 5000, 'at': DateTime.now().subtract(const Duration(hours: 3)).toIso8601String()},
        {'type': 'pilot_net', 'amountPaise': 9400, 'at': DateTime.now().subtract(const Duration(hours: 5)).toIso8601String(), 'meta': {'cash': false}},
        {'type': 'payout', 'amountPaise': 150000, 'at': DateTime.now().subtract(const Duration(days: 1)).toIso8601String()},
      ],
    };
  }
  if (path.endsWith('/pilot/reviews')) {
    return {
      'average': 4.8,
      'count': 126,
      'breakdown': {'5': 96, '4': 20, '3': 6, '2': 2, '1': 2},
      'compliments': {'polite': 58, 'on_time': 47, 'knew_route': 31, 'safe': 24, 'clean_vehicle': 9},
      'items': [
        {'rating': 5, 'tags': ['on_time', 'knew_route', 'polite'], 'serviceType': 'bike'},
        {'rating': 4, 'tags': ['safe'], 'serviceType': 'auto'},
        {'rating': 5, 'tags': ['on_time'], 'serviceType': 'bike'},
        {'rating': 2, 'tags': ['late'], 'serviceType': 'auto'},
        {'rating': 5, 'tags': [], 'serviceType': 'bike'},
      ],
    };
  }
  if (path.endsWith('/pilot/rides/active')) return {'ride': state['active']};
  if (path.contains('/pilot/rides/ride-1')) return state['active'] ?? _ride('pilot_assigned');
  if (path.endsWith('/pilot/rides/offers')) return {'items': []};
  return <String, dynamic>{};
}

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.state);
  final Map<String, dynamic> state;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    final body = jsonEncode({'ok': true, 'data': _route(options.method, options.path, state)});
    return ResponseBody.fromString(body, 200, headers: {
      Headers.contentTypeHeader: ['application/json'],
    });
  }

  @override
  void close({bool force = false}) {}
}

class _MemoryStore extends SecureStore {
  _MemoryStore(this._m);
  final Map<String, String> _m;
  @override
  Future<void> write(String key, String value) async => _m[key] = value;
  @override
  Future<String?> read(String key) async => _m[key];
  @override
  Future<void> delete(String key) async => _m.remove(key);
}

class _FakeBootstrap extends BootstrapController {
  _FakeBootstrap(super.ref, bool maintenance) {
    final json = Map<String, dynamic>.from(_bootstrapJson);
    json['maintenance'] = {..._bootstrapJson['maintenance'] as Map, 'enabled': maintenance};
    state = AsyncValue.data(BootstrapConfig.fromJson(json));
  }
  @override
  Future<void> refresh() async {}
}

class _FakeOffer extends PilotOfferController {
  _FakeOffer(super.ref, Map<String, dynamic>? ride) {
    state = AsyncValue.data(ride);
  }
  @override
  void startPolling() {}
  @override
  Future<void> refresh() async {}
}

// ───────────────────────────── screens ─────────────────────────────

class _Screen {
  const _Screen(this.name, this.build, {this.online = false, this.ride, this.rideState, this.kycStatus = 'not_started', this.shakthiOnly = false, this.duesLimit = false});
  final String name;
  final Widget Function() build;
  final bool online;
  final Map<String, dynamic>? Function()? ride; // offer/active ride shown by the home shell
  final Map<String, dynamic>? rideState;
  final String kycStatus;
  final bool shakthiOnly;
  final bool duesLimit;
}

List<_Screen> _screens() => [
  _Screen('01_language', () => const LanguagePage()),
  _Screen('02_permissions', () => const PermissionsPage()),
  _Screen('03_phone_login', () => const PhoneLoginPage()),
  _Screen('04_otp', () => const OtpPage(phone: '9876543210')),
  _Screen('05_details', () => const DetailsPage()),
  _Screen('06_kyc_hub', () => const KycPage()),
  _Screen('07_doc_capture', () => const DocCapturePage(docId: 'dl')),
  _Screen('08_payout_setup', () => const PayoutPage()),
  _Screen('09_rules', () => const RulesPage()),
  _Screen('10_kyc_review', () => const KycReviewPage(), kycStatus: 'pending'),
  _Screen('11_home_offline', () => const PilotHomeShell(), kycStatus: 'approved'),
  _Screen('12_home_online', () => const PilotHomeShell(), online: true, kycStatus: 'approved'),
  _Screen('13_home_active_trip', () => const PilotHomeShell(), online: true, kycStatus: 'approved', ride: () => _ride('pilot_arriving')),
  _Screen('13b_home_shakthi_only', () => const PilotHomeShell(), online: true, kycStatus: 'approved', shakthiOnly: true),
  _Screen('13c_home_kyc_blocked', () => const PilotHomeShell()),
  _Screen('13d_home_dues_blocked', () => const PilotHomeShell(), kycStatus: 'approved', duesLimit: true),
  _Screen('14_incoming_bike', () => const _Incoming('bike')),
  _Screen('15_incoming_auto', () => const _Incoming('auto')),
  _Screen('16_trip_to_pickup', () => const ActiveRidePage(rideId: 'ride-1'), rideState: {'s': 'pilot_arriving'}),
  _Screen('17_trip_at_pickup', () => const ActiveRidePage(rideId: 'ride-1'), rideState: {'s': 'pilot_arrived'}),
  _Screen('18_trip_on_trip', () => const ActiveRidePage(rideId: 'ride-1'), rideState: {'s': 'in_progress'}),
  _Screen('19_earnings', () => const Scaffold(extendBody: true, body: SafeArea(child: EarningsTab()))),
  _Screen('20_reviews', () => const Scaffold(extendBody: true, body: SafeArea(child: ReviewsTab()))),
  _Screen('21_wallet', () => const WalletPage()),
  _Screen('22_account', () => const PilotAccountPage()),
  _Screen('23_maintenance', () => const MaintenancePage()),
  _Screen('24_update_required', () => const UpdatePage(requiredUpdate: true)),
];

class _Incoming extends StatelessWidget {
  const _Incoming(this.service);
  final String service;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: OrderCard(
      ride: _ride('searching', service: service, deadline: DateTime.now().add(const Duration(seconds: 11)).toUtc().toIso8601String()),
      onSkip: () async {},
      onAccept: () async => true,
    )),
  );
}

// ───────────────────────────── harness ─────────────────────────────

/// Replaces the native Google map. All native calls are no-ops; the view is a flat labelled box.
class _PlaceholderMaps extends MethodChannelGoogleMapsFlutter {
  final _created = <int>{};
  @override
  Future<void> init(int mapId) async {}
  @override
  Future<void> updateMapConfiguration(MapConfiguration configuration, {required int mapId}) async {}
  @override
  Future<void> updateMarkers(MarkerUpdates markerUpdates, {required int mapId}) async {}
  @override
  Future<void> updatePolylines(PolylineUpdates polylineUpdates, {required int mapId}) async {}
  @override
  Future<void> updatePolygons(PolygonUpdates polygonUpdates, {required int mapId}) async {}
  @override
  Future<void> updateCircles(CircleUpdates circleUpdates, {required int mapId}) async {}
  @override
  Future<void> updateHeatmaps(HeatmapUpdates heatmapUpdates, {required int mapId}) async {}
  @override
  Future<void> updateTileOverlays({required Set<TileOverlay> newTileOverlays, required int mapId}) async {}
  @override
  Future<void> updateClusterManagers(ClusterManagerUpdates clusterManagerUpdates, {required int mapId}) async {}
  @override
  Future<void> updateGroundOverlays(GroundOverlayUpdates groundOverlayUpdates, {required int mapId}) async {}
  @override
  Future<void> setMapStyle(String? mapStyle, {required int mapId}) async {}
  @override
  Future<void> animateCamera(CameraUpdate cameraUpdate, {required int mapId}) async {}
  @override
  Future<void> animateCameraWithConfiguration(CameraUpdate cameraUpdate, CameraUpdateAnimationConfiguration configuration, {required int mapId}) async {}
  @override
  Future<void> moveCamera(CameraUpdate cameraUpdate, {required int mapId}) async {}

  @override
  Widget buildViewWithConfiguration(
    int creationId,
    PlatformViewCreatedCallback onPlatformViewCreated, {
    required MapWidgetConfiguration widgetConfiguration,
    MapConfiguration mapConfiguration = const MapConfiguration(),
    MapObjects mapObjects = const MapObjects(),
  }) {
    // build() can run many times per map: report "created" once.
    if (_created.add(creationId)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => onPlatformViewCreated(creationId));
    }
    return Builder(
      builder: (context) => ColoredBox(
        color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF1E232B) : const Color(0xFFE6EBF1),
        child: const Center(child: Text('· map ·', style: TextStyle(fontSize: 11, color: Color(0xFF8A94A3)))),
      ),
    );
  }
}

final _shot = GlobalKey();
var _fontsLoaded = false;

Future<void> _loadFonts() async {
  if (_fontsLoaded) return;
  Future<ByteData> bytes(String path) async => ByteData.sublistView(await File(path).readAsBytes());

  final jakarta = FontLoader(PrilaTheme.fontFamily);
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    jakarta.addFont(bytes('assets/fonts/PlusJakartaSans-$w.ttf'));
  }
  await jakarta.load();

  // PlusJakartaSans has no Telugu glyphs; borrow a system Telugu font so Telugu is measured, not tofu.
  final telugu = FontLoader('PreviewTelugu');
  var haveTelugu = false;
  for (final p in ['C:/Windows/Fonts/Nirmala.ttc', 'C:/Windows/Fonts/Nirmala.ttf', 'C:/Windows/Fonts/NirmalaB.ttf', '/usr/share/fonts/truetype/noto/NotoSansTelugu-Regular.ttf']) {
    if (File(p).existsSync()) {
      telugu.addFont(bytes(p));
      haveTelugu = true;
    }
  }
  if (haveTelugu) await telugu.load();
  _teluguFallback = haveTelugu ? const ['PreviewTelugu'] : const [];

  // Material icon glyphs (tests do not load them by default).
  final icons = FontLoader('MaterialIcons');
  final iconFont = _findMaterialIcons();
  if (iconFont != null) {
    icons.addFont(bytes(iconFont));
    await icons.load();
  }
  // Bottom-nav icons come from the cupertino_icons package font.
  final cupertino = FontLoader('packages/cupertino_icons/CupertinoIcons')
    ..addFont(rootBundle.load('packages/cupertino_icons/assets/CupertinoIcons.ttf'));
  await cupertino.load();
  _fontsLoaded = true;
}

List<String> _teluguFallback = const [];

String? _findMaterialIcons() {
  final root = Platform.environment['FLUTTER_ROOT'] ?? _flutterRootFromExe();
  if (root == null) return null;
  final f = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  return f.existsSync() ? f.path : null;
}

String? _flutterRootFromExe() {
  // flutter_tester lives in <root>/bin/cache/artifacts/engine/<platform>/
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    if (Directory('${dir.path}/bin/cache').existsSync() && File('${dir.path}/bin/flutter').existsSync()) return dir.path;
    dir = dir.parent;
  }
  return null;
}

Future<void> _snap(WidgetTester tester, String path) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File(path)..createSync(recursive: true);
    file.writeAsBytesSync(data!.buffer.asUint8List());
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Google Maps has no native view in tests: stand in with a labelled box so the rest of the screen is real.
  setUpAll(() async {
    await _loadFonts();
    GoogleMapsFlutterPlatform.instance = _PlaceholderMaps();
  });

  const variants = [
    ('en_light', Locale('en'), false),
    ('en_dark', Locale('en'), true),
    ('te_light', Locale('te'), false),
  ];

  for (final (tag, locale, dark) in variants) {
    group(tag, () {
      for (final screen in _screens()) {
        testWidgets(screen.name, (tester) async {
          tester.view.physicalSize = const Size(390 * 2, 844 * 2);
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);

          SharedPreferences.setMockInitialValues({'prila_theme_mode': dark ? 'dark' : 'light'});
          final store = _MemoryStore({
            SecureStore.accessTokenKey: 'tok',
            SecureStore.phoneKey: '+919876543210',
            languageStoreKey: locale.languageCode,
            'kyc_status': screen.kycStatus,
          });
          final api = <String, dynamic>{
            'kycStatus': screen.kycStatus,
            'shakthiOnly': screen.shakthiOnly,
            'duesLimit': screen.duesLimit,
            'active': screen.rideState == null ? null : _ride(screen.rideState!['s'] as String),
          };
          final dio = Dio(BaseOptions(baseUrl: 'https://api.prila.test'))..httpClientAdapter = _FakeAdapter(api);
          dio.interceptors.add(InterceptorsWrapper(onResponse: (r, h) {
            final d = r.data;
            if (d is Map && d.containsKey('data')) r.data = d['data'];
            h.next(r);
          }));

          final base = dark ? PrilaTheme.dark() : PrilaTheme.light();
          TextStyle? fb(TextStyle? s) => s?.copyWith(fontFamilyFallback: _teluguFallback);
          final theme = base.copyWith(
            textTheme: base.textTheme.apply(fontFamilyFallback: _teluguFallback),
            appBarTheme: base.appBarTheme.copyWith(titleTextStyle: fb(base.appBarTheme.titleTextStyle)),
            chipTheme: base.chipTheme.copyWith(
              labelStyle: fb(base.chipTheme.labelStyle),
              secondaryLabelStyle: fb(base.chipTheme.secondaryLabelStyle),
            ),
            outlinedButtonTheme: OutlinedButtonThemeData(
              style: base.outlinedButtonTheme.style?.copyWith(
                textStyle: WidgetStatePropertyAll(fb(const TextStyle(fontFamily: PrilaTheme.fontFamily, fontWeight: FontWeight.w600))),
              ),
            ),
            segmentedButtonTheme: SegmentedButtonThemeData(
              style: base.segmentedButtonTheme.style?.copyWith(
                textStyle: WidgetStatePropertyAll(fb(const TextStyle(fontFamily: PrilaTheme.fontFamily, fontWeight: FontWeight.w600))),
              ),
            ),
          );

          final offer = screen.ride?.call() ?? (screen.rideState == null ? null : _ride(screen.rideState!['s'] as String));

          await tester.pumpWidget(
            RepaintBoundary(
              key: _shot,
              child: ProviderScope(
                overrides: [
                  dioProvider.overrideWithValue(dio),
                  secureStoreProvider.overrideWithValue(store),
                  bootstrapProvider.overrideWith((ref) => _FakeBootstrap(ref, screen.name == '23_maintenance')),
                  pilotPositionProvider.overrideWith((ref) => Stream.value(const LatLng(17.4402, 78.3811))),
                  pilotOnlineProvider.overrideWith((ref) => screen.online),
                  pilotOfferProvider.overrideWith((ref) => _FakeOffer(ref, offer)),
                ],
                child: MaterialApp(
                  debugShowCheckedModeBanner: false,
                  theme: theme,
                  locale: locale,
                  localizationsDelegates: AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  home: screen.build(),
                ),
              ),
            ),
          );
          // Let fake-API futures resolve; countdown / map timers never settle, so no pumpAndSettle.
          for (var i = 0; i < 12; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }

          final err = tester.takeException();
          await _snap(tester, 'test/screen_previews/$tag/${screen.name}.png');

          // Dispose the tree so map watchdog / countdown timers are cancelled before the test ends.
          await tester.pumpWidget(const SizedBox());
          expect(err, isNull, reason: '${screen.name} [$tag] threw while rendering');
        });
      }
    });
  }
}
