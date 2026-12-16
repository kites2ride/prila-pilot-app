import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilot/core/config/bootstrap_models.dart';
import 'package:pilot/core/config/bootstrap_provider.dart';
import 'package:pilot/core/support/support_config.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/auth/presentation/login_help_sheet.dart';
import 'package:pilot/features/auth/presentation/phone_login_page.dart';
import 'package:pilot/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeBootstrap extends BootstrapController {
  _FakeBootstrap(super.ref);
  @override
  Future<void> refresh() async {
    state = AsyncValue.data(BootstrapConfig.safeDefaults());
  }
}

/// Scripted /public/support-config: set [body] for a 200, or [fail] to simulate no network.
class _FakeSupportApi implements HttpClientAdapter {
  Map<String, dynamic>? body;
  bool fail = false;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    if (fail || body == null) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> _cfg(String phone, {String? wa, String hours = ''}) => {
  'pilotSupportPhone': phone,
  'pilotSupportWhatsApp': wa ?? phone,
  'customerSupportPhone': '+910000000001',
  'customerSupportWhatsApp': '+910000000001',
  'supportHoursEn': hours.isEmpty ? '' : hours,
  'supportHoursTe': hours.isEmpty ? '' : 'TE $hours',
};

late _FakeSupportApi api;

Widget _app(
  Widget home, {
  String locale = 'en',
  ThemeData? theme,
  SharedPreferences? prefs,
}) => ProviderScope(
  overrides: [
    bootstrapProvider.overrideWith((ref) => _FakeBootstrap(ref)),
    supportDioProvider.overrideWithValue(
      Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = api,
    ),
    if (prefs != null) sharedPreferencesProvider.overrideWithValue(prefs),
  ],
  child: MaterialApp(
    theme: theme ?? PrilaTheme.light(),
    locale: Locale(locale),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: home,
  ),
);

class _Host extends StatelessWidget {
  const _Host({required this.launch});
  final UriLauncher launch;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextButton(
        onPressed: () => LoginHelpSheet.show(context, launch: launch),
        child: const Text('open'),
      ),
    ),
  );
}

void main() {
  setUp(() {
    api = _FakeSupportApi()..body = _cfg('+91 98765 43210');
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('tapping Help on the login screen opens the help sheet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400 * 2, 900 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(const PhoneLoginPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Help'));
    await tester.pumpAndSettle();

    expect(find.text('Login help'), findsOneWidget);
    expect(find.text('Not receiving OTP?'), findsOneWidget);
    expect(find.text('Changed your mobile number?'), findsOneWidget);
    expect(find.text('New to Prila Pilot?'), findsOneWidget);
    expect(find.byKey(const Key('support-call')), findsOneWidget);
    expect(find.byKey(const Key('support-whatsapp')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Call and WhatsApp launch tel: and a prefilled wa.me link; buttons are >= 48dp',
    (tester) async {
      tester.view.physicalSize = const Size(400 * 2, 900 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final launched = <Uri>[];

      await tester.pumpWidget(
        _app(
          _Host(
            launch: (u) async {
              launched.add(u);
              return true;
            },
          ),
        ),
      );
      final container = ProviderScope.containerOf(
        tester.element(find.text('open')),
      );
      await tester.runAsync(() => container.read(supportConfigProvider.notifier).refresh());
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(
        tester.getSize(find.byKey(const Key('support-call'))).height,
        greaterThanOrEqualTo(48),
      );
      expect(
        tester.getSize(find.byKey(const Key('support-whatsapp'))).height,
        greaterThanOrEqualTo(48),
      );

      await tester.tap(find.byKey(const Key('support-call')));
      await tester.pump();
      expect(launched.single.scheme, 'tel');
      expect(launched.single.toString(), 'tel:+919876543210');

      await tester.tap(find.byKey(const Key('support-whatsapp')));
      await tester.pump();
      final wa = launched.last;
      expect(wa.host, 'wa.me');
      expect(wa.path, '/919876543210');
      expect(
        wa.queryParameters['text'],
        'Hi Prila Support, I need help logging into the Pilot app',
      );
    },
  );

  testWidgets(
    'falls back to a snackbar when no dialer / WhatsApp / number is available',
    (tester) async {
      tester.view.physicalSize = const Size(400 * 2, 900 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _app(_Host(launch: (_) async => false)),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('support-call')));
      await tester.pump();
      expect(find.textContaining("Couldn't open the dialer"), findsOneWidget);

      await tester.tap(find.byKey(const Key('support-whatsapp')));
      await tester.pump();
      expect(find.textContaining("WhatsApp isn't available"), findsOneWidget);
    },
  );

  testWidgets(
    'Telugu sheet renders localized, in dark mode, without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(360 * 2, 640 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _app(
          _Host(launch: (_) async => true),
          locale: 'te',
          theme: PrilaTheme.dark(),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('లాగిన్ సహాయం'), findsOneWidget);
      expect(find.text('సపోర్ట్‌కు కాల్ చేయండి'), findsOneWidget);
      expect(find.text('వాట్సాప్ సపోర్ట్'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'a changed /support-config response updates the displayed and dialed number',
    (tester) async {
      tester.view.physicalSize = const Size(400 * 2, 900 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final launched = <Uri>[];
      Future<bool> launch(Uri u) async {
        launched.add(u);
        return true;
      }

      api.body = _cfg('+919876543210', hours: 'Mon-Sat 9 AM-9 PM');
      await tester.pumpWidget(_app(_Host(launch: launch)));
      final container = ProviderScope.containerOf(
        tester.element(find.text('open')),
      );
      await tester.runAsync(() => container.read(supportConfigProvider.notifier).refresh());

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const Key('help-number'))).data,
          '+91 98765 43210');
      expect(find.text('Support hours: Mon-Sat 9 AM-9 PM'), findsOneWidget);
      await tester.tap(find.byKey(const Key('support-call')));
      await tester.pump();
      expect(launched.last.toString(), 'tel:+919876543210');
      Navigator.of(tester.element(find.byKey(const Key('support-call')))).pop();
      await tester.pumpAndSettle();

      // Admin changes the number; next background refresh picks it up.
      api.body = _cfg('+917000000099', wa: '+917000000088');
      await tester.runAsync(() => container.read(supportConfigProvider.notifier).refresh());
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const Key('help-number'))).data,
          '+91 70000 00099');
      await tester.tap(find.byKey(const Key('support-call')));
      await tester.pump();
      expect(launched.last.toString(), 'tel:+917000000099');
      await tester.tap(find.byKey(const Key('support-whatsapp')));
      await tester.pump();
      expect(launched.last.path, '/917000000088');

      // Persisted: a cold start with no network shows the last-known number.
      final prefs = await tester.runAsync(SharedPreferences.getInstance);
      expect(prefs!.getString(SupportConfigRepository.phoneKey), '+917000000099');
    },
  );

  testWidgets(
    'login page mount refreshes support config in the background',
    (tester) async {
      tester.view.physicalSize = const Size(400 * 2, 900 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      api.body = _cfg('+918111111111');
      await tester.pumpWidget(_app(const PhoneLoginPage()));
      await tester.pumpAndSettle();
      expect(api.calls, 1);
      await tester.tap(find.text('Help'));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const Key('help-number'))).data,
          '+91 81111 11111');
    },
  );

  testWidgets(
    'network failure on cold start opens the sheet cleanly with no built-in number',
    (tester) async {
      tester.view.physicalSize = const Size(400 * 2, 900 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      api.fail = true;
      final launched = <Uri>[];

      await tester.pumpWidget(
        _app(const PhoneLoginPage()),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Help'));
      await tester.pumpAndSettle();

      expect(find.text('Login help'), findsOneWidget);
      expect(find.byKey(const Key('help-number')), findsNothing);
      expect(find.byKey(const Key('help-hours')), findsNothing);
      await tester.tap(find.byKey(const Key('support-call')));
      await tester.pump();
      expect(find.textContaining("Couldn't open the dialer"), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(launched, isEmpty);
    },
  );

  testWidgets(
    'network failure with a previously cached number keeps showing the cached number',
    (tester) async {
      tester.view.physicalSize = const Size(400 * 2, 900 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        SupportConfigRepository.phoneKey: '+917222222222',
        SupportConfigRepository.whatsAppKey: '+917222222222',
        SupportConfigRepository.hoursEnKey: 'Daily 8-8',
        SupportConfigRepository.hoursTeKey: 'రోజూ 8-8',
      });
      final prefs = await tester.runAsync(SharedPreferences.getInstance);
      api.fail = true;
      final launched = <Uri>[];

      await tester.pumpWidget(
        _app(
          _Host(
            launch: (u) async {
              launched.add(u);
              return true;
            },
          ),
          prefs: prefs,
          locale: 'te',
        ),
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(_Host)),
      );
      await tester.runAsync(() => container.read(supportConfigProvider.notifier).refresh());
      await tester.tap(find.byType(TextButton));
      await tester.pumpAndSettle();

      expect(tester.widget<Text>(find.byKey(const Key('help-number'))).data,
          '+91 72222 22222');
      expect(find.text('సపోర్ట్ సమయాలు: రోజూ 8-8'), findsOneWidget);
      await tester.tap(find.byKey(const Key('support-call')));
      await tester.pump();
      expect(launched.single.toString(), 'tel:+917222222222');
      expect(tester.takeException(), isNull);
    },
  );
}
