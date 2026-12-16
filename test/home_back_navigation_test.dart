// System back on PilotHomeShell: secondary tabs return to Requests, a trip blocks exit,
// and an idle Requests tab needs a second press within 2 s.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilot/core/config/bootstrap_models.dart';
import 'package:pilot/core/config/bootstrap_provider.dart';
import 'package:pilot/core/network/api_client.dart';
import 'package:pilot/core/storage/secure_store.dart';
import 'package:pilot/core/widgets/prila_bottom_nav.dart';
import 'package:pilot/features/home/presentation/pilot_home_shell.dart';
import 'package:pilot/features/money/presentation/reviews_tab.dart';
import 'package:pilot/features/rides/application/pilot_ride_session.dart';
import 'package:pilot/l10n/app_localizations.dart';

class _EmptyAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? r, Future<void>? c) async =>
      ResponseBody.fromString(jsonEncode({'ok': true, 'data': <String, dynamic>{}}), 200,
          headers: {Headers.contentTypeHeader: ['application/json']});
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

Future<void> _pumpShell(WidgetTester tester, {Map<String, dynamic>? ride}) async {
  tester.view.physicalSize = const Size(390 * 2, 844 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.prila.test'))..httpClientAdapter = _EmptyAdapter();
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
        pilotOnlineProvider.overrideWith((ref) => false),
        pilotOfferProvider.overrideWith((ref) => _Offer(ref, ride)),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const PilotHomeShell(),
      ),
    ),
  );
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

int _navIndex(WidgetTester tester) => tester.widget<PrilaBottomNav>(find.byType(PrilaBottomNav)).index;

void main() {
  testWidgets('back on Reviews tab returns to Requests instead of popping the shell', (tester) async {
    await _pumpShell(tester);
    await tester.tap(find.text('Reviews'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(ReviewsTab), findsOneWidget);
    expect(_navIndex(tester), 2);

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(PilotHomeShell), findsOneWidget);
    expect(_navIndex(tester), 0);
    expect(find.byType(ReviewsTab), findsNothing);

    // Dispose the tree and flush zero-duration timers from the tab's network calls.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('idle Requests tab needs a second back press within 2 s to exit', (tester) async {
    await _pumpShell(tester);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Press back again to exit'), findsOneWidget);
    expect(find.byType(PilotHomeShell), findsOneWidget);

    // Window lapses: the next press only re-arms.
    await tester.pump(const Duration(seconds: 3));
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byType(PilotHomeShell), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('back never exits during an active trip', (tester) async {
    await _pumpShell(tester, ride: {'id': 'r1', 'status': 'pilot_arriving'});
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byType(PilotHomeShell), findsOneWidget);
    expect(find.text('Press back again to exit'), findsNothing);
  });
}
