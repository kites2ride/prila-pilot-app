// Cold start with a valid session and a slow GET /pilot/kyc: the KYC screen must never flash
// before Home, and a later revoke must redirect (not stack routes).
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilot/core/config/bootstrap_models.dart';
import 'package:pilot/core/config/bootstrap_provider.dart';
import 'package:pilot/core/locale/locale_controller.dart';
import 'package:pilot/core/network/api_client.dart';
import 'package:pilot/core/router/app_router.dart';
import 'package:pilot/core/storage/secure_store.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/home/presentation/pilot_home_shell.dart';
import 'package:pilot/features/kyc/presentation/kyc_page.dart';
import 'package:pilot/features/kyc/presentation/kyc_review_page.dart';
import 'package:pilot/features/rides/application/pilot_ride_session.dart';
import 'package:pilot/l10n/app_localizations.dart';

class _KycAdapter implements HttpClientAdapter {
  _KycAdapter(this.delay, this.statuses);
  final Duration delay;
  final List<String> statuses; // served in order, last one repeats
  var calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? r,
    Future<void>? c,
  ) async {
    var data = <String, dynamic>{};
    if (o.path == '/pilot/kyc') {
      await Future<void>.delayed(delay);
      final s = statuses[calls < statuses.length ? calls : statuses.length - 1];
      calls++;
      data = {
        'status': s,
        'profile': {'complete': true},
      };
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

class _MemStore extends SecureStore {
  _MemStore(this.m);
  final Map<String, String> m;
  @override
  Future<void> write(String key, String value) async => m[key] = value;
  @override
  Future<String?> read(String key) async => m[key];
  @override
  Future<void> delete(String key) async => m.remove(key);
}

class _Bootstrap extends BootstrapController {
  _Bootstrap(super.ref) {
    state = AsyncValue.data(BootstrapConfig.safeDefaults());
  }
  @override
  Future<void> refresh() async {}
}

class _Offer extends PilotOfferController {
  _Offer(super.ref) {
    state = const AsyncValue.data(null);
  }
  @override
  void startPolling() {}
  @override
  Future<void> refresh() async {}
}

Future<_KycAdapter> _boot(
  WidgetTester tester, {
  String? cachedKyc,
  required List<String> served,
}) async {
  tester.view.physicalSize = const Size(390 * 2, 844 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final adapter = _KycAdapter(const Duration(seconds: 2), served);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.prila.test'))
    ..httpClientAdapter = adapter;
  dio.interceptors.add(
    InterceptorsWrapper(
      onResponse: (r, h) {
        final d = r.data;
        if (d is Map && d.containsKey('data')) r.data = d['data'];
        h.next(r);
      },
    ),
  );
  final store = _MemStore({
    SecureStore.accessTokenKey: 'tok',
    SecureStore.permissionsDoneKey: '1',
    languageStoreKey: 'en',
    'kyc_status': ?cachedKyc,
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        dioProvider.overrideWithValue(dio),
        secureStoreProvider.overrideWithValue(store),
        bootstrapProvider.overrideWith((ref) => _Bootstrap(ref)),
        pilotOnlineProvider.overrideWith((ref) => false),
        pilotOfferProvider.overrideWith((ref) => _Offer(ref)),
      ],
      child: Consumer(
        builder: (context, ref, _) => MaterialApp.router(
          theme: PrilaTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: ref.watch(appRouterProvider),
        ),
      ),
    ),
  );
  return adapter;
}

Future<void> _settleOut(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 12));
}

void main() {
  testWidgets(
    'no cached status + slow profile: KYC screen never shows, Home appears once approved',
    (tester) async {
      await _boot(tester, served: ['approved']);

      // Whole 2 s loading window: only the splash, never the KYC hub.
      for (var i = 0; i < 18; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          find.byType(KycPage),
          findsNothing,
          reason: 'KYC flashed at ${i * 100} ms',
        );
        expect(find.byType(PilotHomeShell), findsNothing);
      }

      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(KycPage), findsNothing);
      expect(find.byType(PilotHomeShell), findsOneWidget);
      await _settleOut(tester);
    },
  );

  testWidgets(
    'cached approved: Home immediately; a later revoke redirects to review without stacking',
    (tester) async {
      await _boot(tester, cachedKyc: 'approved', served: ['pending']);

      // Home shows without waiting for the 2 s profile call.
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(PilotHomeShell), findsOneWidget);
      expect(find.byType(KycPage), findsNothing);

      // Background refresh lands: approval revoked -> redirected (replaced), Home is gone.
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(KycReviewPage), findsOneWidget);
      expect(find.byType(PilotHomeShell), findsNothing);
      await _settleOut(tester);
    },
  );
}
