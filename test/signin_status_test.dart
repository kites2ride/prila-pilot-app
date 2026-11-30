import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/auth/presentation/phone_login_page.dart';
import 'package:pilot/features/rides/presentation/ride_status_text.dart';
import 'package:pilot/l10n/app_localizations.dart';

Widget _app(ThemeData theme, Widget home) => ProviderScope(
      child: MaterialApp(
        theme: theme,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: home,
      ),
    );

void main() {
  for (final entry in {'light': PrilaTheme.light(), 'dark': PrilaTheme.dark()}.entries) {
    testWidgets('sign-in fits a small phone with the keyboard up (${entry.key})', (tester) async {
      tester.view.physicalSize = const Size(320 * 2, 568 * 2);
      tester.view.devicePixelRatio = 2;
      tester.view.viewInsets = const FakeViewPadding(bottom: 280 * 2);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_app(entry.value, const PhoneLoginPage()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Send OTP'), findsOneWidget);
      expect(find.text('Enter 10-digit mobile number'), findsOneWidget);

      // Disabled below 10 digits, enabled at 10; letters are filtered out.
      await tester.enterText(find.byType(TextField), '98ab765');
      await tester.pump();
      expect((tester.widget<TextField>(find.byType(TextField)).controller!).text, '98765');
      await tester.enterText(find.byType(TextField), '9876543210');
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('ride status is always plain words, never snake_case', (tester) async {
    late AppLocalizations l10n;
    await tester.pumpWidget(
      _app(
        PrilaTheme.light(),
        Builder(builder: (context) {
          l10n = AppLocalizations.of(context);
          return const SizedBox();
        }),
      ),
    );
    expect(formatRideStatus(l10n, 'pilot_assigned'), 'Heading to pickup');
    expect(formatRideStatus(l10n, 'en_route'), 'Heading to pickup');
    expect(formatRideStatus(l10n, 'pilot_arrived'), 'Arrived at pickup • Ask rider for OTP');
    expect(formatRideStatus(l10n, 'in_progress'), 'Trip in progress');
    expect(formatRideStatus(l10n, 'some_new_status'), 'Some new status');
    expect(formatRideStatus(l10n, null), 'Active ride');
  });
}
