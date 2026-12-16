import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pilot/core/errors/app_failure.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/auth/data/auth_repository.dart';
import 'package:pilot/features/auth/presentation/otp_page.dart';
import 'package:pilot/l10n/app_localizations.dart';

class _FakeAuthRepository implements AuthRepository {
  int requestCount = 0;
  AppFailure? failWith;
  Completer<void>? gate;
  final verified = <String>[];
  AppFailure? verifyFails;

  @override
  Future<String?> requestOtp(String phone) async {
    requestCount++;
    await gate?.future;
    if (failWith != null) throw failWith!;
    return null;
  }

  @override
  Future<void> verifyOtp(String phone, String code) async {
    verified.add(code);
    if (verifyFails != null) throw verifyFails!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _app(_FakeAuthRepository repo) => ProviderScope(
  overrides: [authRepositoryProvider.overrideWithValue(repo)],
  child: MaterialApp(
    theme: PrilaTheme.light(),
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: const OtpPage(phone: '9876543210'),
  ),
);

Finder get _resendButton => find.widgetWithText(TextButton, 'Resend code');

void main() {
  testWidgets('Resend code is disabled during the initial 30s countdown', (t) async {
    final repo = _FakeAuthRepository();
    await t.pumpWidget(_app(repo));

    expect(find.text('Resend code in 00:30'), findsOneWidget);
    expect(_resendButton, findsNothing);

    await t.pump(const Duration(seconds: 29));
    expect(find.text('Resend code in 00:01'), findsOneWidget);
    expect(_resendButton, findsNothing);
    expect(repo.requestCount, 0);
  });

  testWidgets('after 30s Resend code is enabled; tap resends and restarts timer', (t) async {
    final repo = _FakeAuthRepository();
    await t.pumpWidget(_app(repo));
    await t.enterText(find.byType(TextField), '123');

    await t.pump(const Duration(seconds: 30));
    expect(_resendButton, findsOneWidget);
    expect(t.getSize(_resendButton).height, greaterThanOrEqualTo(48));
    expect(t.widget<TextButton>(_resendButton).onPressed, isNotNull);

    await t.tap(_resendButton);
    await t.pump();
    await t.pump();

    expect(repo.requestCount, 1);
    expect(find.text('Resend code in 00:30'), findsOneWidget);
    expect(_resendButton, findsNothing);
    // Previous OTP input cleared.
    expect(t.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);

    // Tear down cleanly (timer cancelled in dispose).
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('429 shows the localized cooldown message and restarts the timer', (t) async {
    final repo = _FakeAuthRepository()
      ..failWith = const ServerFailure('rate', statusCode: 429);
    await t.pumpWidget(_app(repo));
    await t.pump(const Duration(seconds: 30));

    await t.tap(_resendButton);
    await t.pump();
    await t.pump();

    expect(find.textContaining('Too many attempts'), findsOneWidget);
    expect(find.text('Resend code in 00:30'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('countdown text is muted with tabular figures and ticks once a second', (t) async {
    await t.pumpWidget(_app(_FakeAuthRepository()));
    final style = t.widget<Text>(find.text('Resend code in 00:30')).style!;
    expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));
    await t.pump(const Duration(seconds: 12));
    expect(find.text('Resend code in 00:18'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('leaving the screen cancels the timer (no pending timer)', (t) async {
    await t.pumpWidget(_app(_FakeAuthRepository()));
    await t.pump(const Duration(seconds: 5));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 40));
  });

  testWidgets('one tap = one SMS: Resend is guarded while the request is in flight', (t) async {
    final repo = _FakeAuthRepository()..gate = Completer<void>();
    await t.pumpWidget(_app(repo));
    await t.pump(const Duration(seconds: 30));
    await t.tap(_resendButton);
    await t.pump();
    expect(t.widget<TextButton>(find.byType(TextButton).last).onPressed, isNull);
    await t.tap(find.byType(TextButton).last, warnIfMissed: false);
    await t.pump();
    expect(repo.requestCount, 1);
    repo.gate!.complete();
    await t.pump();
    await t.pump();
    expect(repo.requestCount, 1);
    expect(find.text('New code sent'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('a failed resend shows a localized error and keeps Resend available', (t) async {
    final repo = _FakeAuthRepository()..failWith = const ServerFailure('boom', statusCode: 500);
    await t.pumpWidget(_app(repo));
    await t.pump(const Duration(seconds: 30));
    await t.tap(_resendButton);
    await t.pump();
    await t.pump();
    expect(find.text("Couldn't send the OTP. Please try again."), findsOneWidget);
    expect(_resendButton, findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('429 with Retry-After restarts the cooldown from the server value', (t) async {
    final repo = _FakeAuthRepository()
      ..failWith = const ServerFailure('rate', statusCode: 429, retryAfter: Duration(seconds: 45));
    await t.pumpWidget(_app(repo));
    await t.pump(const Duration(seconds: 30));
    await t.tap(_resendButton);
    await t.pump();
    await t.pump();
    expect(find.text('Resend code in 00:45'), findsOneWidget);
    await t.pump(const Duration(seconds: 45));
    expect(_resendButton, findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  group('autofill and auto-verify', () {
    testWidgets('field declares oneTimeCode and the Verify button waits for a full code', (t) async {
      await t.pumpWidget(_app(_FakeAuthRepository()));
      expect(t.widget<TextField>(find.byType(TextField)).autofillHints, contains(AutofillHints.oneTimeCode));
      await t.enterText(find.byType(TextField), '123');
      await t.pump();
      expect(find.text('Verify'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('verifies as soon as the 4th digit is entered, once', (t) async {
      final repo = _FakeAuthRepository();
      await t.pumpWidget(_app(repo));
      await t.enterText(find.byType(TextField), '123');
      await t.pump();
      expect(repo.verified, isEmpty);
      await t.enterText(find.byType(TextField), '1234');
      await t.pump();
      await t.pump();
      expect(repo.verified, ['1234']);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('a wrong code shows a message, clears the field and verifies the next full code', (t) async {
      final repo = _FakeAuthRepository()..verifyFails = const ServerFailure('Invalid OTP', statusCode: 400);
      await t.pumpWidget(_app(repo));
      await t.enterText(find.byType(TextField), '1111');
      await t.pump();
      await t.pump();
      expect(find.text('Invalid OTP'), findsOneWidget);
      expect(t.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
      await t.enterText(find.byType(TextField), '2222');
      await t.pump();
      await t.pump();
      expect(repo.verified, ['1111', '2222']);
      await t.pumpWidget(const SizedBox());
    });
  });

  group('single hidden field + digit cells', () {
    testWidgets('4 digits fill the cells, trigger verify, and no selection UI is possible', (t) async {
      final repo = _FakeAuthRepository();
      await t.pumpWidget(_app(repo));
      expect(find.text('Enter the 4-digit code sent to'), findsOneWidget);
      expect(find.text('+91 98765 43210'), findsOneWidget);

      // Exactly one TextField, configured with no selection handles / cursor.
      final field = t.widget<TextField>(find.byType(TextField));
      expect(find.byType(TextField), findsOneWidget);
      expect(field.enableInteractiveSelection, isFalse);
      expect(field.showCursor, isFalse);
      expect(field.maxLength, 4);
      expect(field.keyboardType, TextInputType.number);

      await t.enterText(find.byType(TextField), '4821');
      await t.pump();
      for (final d in ['4', '8', '2', '1']) {
        expect(find.text(d), findsOneWidget);
      }
      await t.pump();
      expect(repo.verified, ['4821']);
      expect(find.byType(TextSelectionToolbar), findsNothing);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('error border on all cells, cleared when the user edits', (t) async {
      final repo = _FakeAuthRepository()..verifyFails = const ServerFailure('Invalid OTP', statusCode: 400);
      await t.pumpWidget(_app(repo));
      await t.enterText(find.byType(TextField), '1111');
      await t.pump();
      await t.pump();
      Iterable<BoxDecoration> cells() => t
          .widgetList<Container>(find.byType(Container))
          .map((c) => c.decoration)
          .whereType<BoxDecoration>()
          .where((d) => d.borderRadius == BorderRadius.circular(12) && d.border != null);
      final errorColor = Theme.of(t.element(find.byType(OtpPage))).colorScheme.error;
      expect(cells().length, 4);
      expect(cells().every((d) => (d.border! as Border).top.color == errorColor), isTrue);
      await t.enterText(find.byType(TextField), '2');
      await t.pump();
      expect(find.text('Invalid OTP'), findsNothing);
      expect(cells().any((d) => (d.border! as Border).top.color == errorColor), isFalse);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('Verify is full width, 52dp tall', (t) async {
      await t.pumpWidget(_app(_FakeAuthRepository()));
      final size = t.getSize(find.widgetWithText(InkWell, 'Verify'));
      expect(size.height, 52);
      await t.pumpWidget(const SizedBox());
    });
  });

  group('Change number', () {
    Future<void> pumpRouter(WidgetTester t, {required bool fromLogin}) async {
      final router = GoRouter(
        initialLocation: fromLogin ? '/login' : '/otp',
        routes: [
          GoRoute(
            path: '/login',
            builder: (_, state) => Scaffold(body: Text('LOGIN ${(state.extra as Map?)?['phone'] ?? ''}')),
          ),
          GoRoute(path: '/otp', builder: (_, _) => const OtpPage(phone: '9876543210')),
        ],
      );
      await t.pumpWidget(
        ProviderScope(
          overrides: [authRepositoryProvider.overrideWithValue(_FakeAuthRepository())],
          child: MaterialApp.router(
            routerConfig: router,
            theme: PrilaTheme.light(),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
          ),
        ),
      );
      await t.pump();
      if (fromLogin) {
        router.push('/otp');
        await t.pumpAndSettle(const Duration(milliseconds: 50));
      }
    }

    testWidgets('pops back to the phone screen when pushed from login', (t) async {
      await pumpRouter(t, fromLogin: true);
      await t.tap(find.text('Change'));
      await t.pumpAndSettle();
      expect(find.byType(OtpPage), findsNothing);
      expect(find.textContaining('LOGIN'), findsOneWidget);
    });

    testWidgets('with no back stack it opens login with the number preserved', (t) async {
      await pumpRouter(t, fromLogin: false);
      await t.tap(find.text('Change'));
      await t.pumpAndSettle();
      expect(find.text('LOGIN 9876543210'), findsOneWidget);
    });
  });

  for (final dark in [false, true]) {
    testWidgets('Telugu ${dark ? 'dark' : 'light'}: countdown, resend and change number', (t) async {
      await t.pumpWidget(
        ProviderScope(
          overrides: [authRepositoryProvider.overrideWithValue(_FakeAuthRepository())],
          child: MaterialApp(
            theme: dark ? PrilaTheme.dark() : PrilaTheme.light(),
            locale: const Locale('te'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const OtpPage(phone: '9876543210'),
          ),
        ),
      );
      expect(find.text('00:30 లో కోడ్ మళ్లీ పంపండి'), findsOneWidget);
      expect(find.text('మార్చండి'), findsOneWidget);
      await t.pump(const Duration(seconds: 30));
      expect(find.text('కోడ్ మళ్లీ పంపండి'), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }
}
