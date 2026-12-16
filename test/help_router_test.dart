import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilot/core/support/support_config.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/account/presentation/pilot_account_page.dart';
import 'package:pilot/features/auth/presentation/login_help_sheet.dart';
import 'package:pilot/features/kyc/data/kyc_repository.dart';
import 'package:pilot/features/support/application/help_router.dart';
import 'package:pilot/features/support/domain/help_context.dart';
import 'package:pilot/features/support/presentation/active_ride_help_sheet.dart';
import 'package:pilot/features/support/presentation/support_page.dart';
import 'package:pilot/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

late SharedPreferences _prefs;
final _launched = <Uri>[];

Future<bool> _launch(Uri u) async {
  _launched.add(u);
  return true;
}

/// A host with one button per context. No auth, no bootstrap: Help must work signed out.
class _Host extends StatelessWidget {
  const _Host(this.help, {this.onUnreachable});
  final HelpContext help;
  final VoidCallback? onUnreachable;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextButton(
        onPressed: () => HelpRouter.open(context, help, onCustomerUnreachable: onUnreachable, launch: _launch),
        child: const Text('open'),
      ),
    ),
  );
}

Widget _app(Widget home, {ThemeData? theme, Locale locale = const Locale('en')}) => ProviderScope(
  overrides: [
    sharedPreferencesProvider.overrideWithValue(_prefs),
    kycStatusProvider.overrideWith((ref) => Completer<KycStatus>().future),
    payoutProvider.overrideWith((ref) => Completer<PayoutSummary>().future),
  ],
  child: MaterialApp(
    theme: theme ?? PrilaTheme.light(),
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: home,
  ),
);

void _tall(WidgetTester t) {
  t.view.physicalSize = const Size(400 * 2, 1800 * 2);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({
      SupportConfigRepository.phoneKey: '+919876543210',
      SupportConfigRepository.whatsAppKey: '+919876543211',
    });
    _prefs = await SharedPreferences.getInstance();
  });
  setUp(_launched.clear);

  testWidgets('preLogin opens LoginHelpSheet without any auth state', (tester) async {
    _tall(tester);
    await tester.pumpWidget(_app(const _Host(HelpContext.preLogin())));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginHelpSheet), findsOneWidget);
    expect(find.text('Not receiving OTP?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('support-call')));
    await tester.pump();
    expect(_launched.single.toString(), 'tel:+919876543210');
    await tester.tap(find.byKey(const Key('support-whatsapp')));
    await tester.pump();
    expect(_launched.last.path, '/919876543211');
    expect(_launched.last.queryParameters['text'], contains('logging into the Pilot app'));
  });

  testWidgets('general: Account Help row and the login sheet "more topics" open the same SupportPage', (tester) async {
    _tall(tester);
    await tester.pumpWidget(_app(const PilotAccountPage()));
    await tester.pump();
    await tester.ensureVisible(find.text('Help & Support'));
    await tester.tap(find.text('Help & Support'));
    await tester.pumpAndSettle();
    expect(find.byType(SupportPage), findsOneWidget);
    expect(tester.widget<SupportPage>(find.byType(SupportPage)).helpContext, isA<GeneralHelp>());
    for (final t in ['How earnings & cash dues work', 'Rides & dispatch', 'How to register & complete KYC', 'Safety']) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
    expect(find.byKey(const Key('ride-id-pill')), findsNothing);
    expect(find.byKey(const Key('support-call')), findsOneWidget);

  });

  testWidgets('general: the pre-login sheet "More help topics" opens that same SupportPage', (tester) async {
    _tall(tester);
    await tester.pumpWidget(_app(const _Host(HelpContext.preLogin())));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('help-more-topics')));
    await tester.pumpAndSettle();
    expect(find.byType(SupportPage), findsOneWidget);
    expect(tester.widget<SupportPage>(find.byType(SupportPage)).helpContext, isA<GeneralHelp>());
  });

  testWidgets('kyc: focuses on documents + photo tips, WhatsApp names KYC', (tester) async {
    _tall(tester);
    await tester.pumpWidget(_app(const _Host(HelpContext.kyc())));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Document photo tips'), findsOneWidget);
    expect(find.text('How to register & complete KYC'), findsOneWidget);
    expect(find.text('Rides & dispatch'), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('support-whatsapp')));
    await tester.tap(find.byKey(const Key('support-whatsapp')));
    await tester.pump();
    expect(_launched.single.queryParameters['text'], contains('KYC'));
    await tester.tap(find.text('Document photo tips'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Blurry or dark photos'), findsOneWidget);
  });

  testWidgets('ride: Ride ID pill (1dp border) is shown and passed to WhatsApp', (tester) async {
    _tall(tester);
    await tester.pumpWidget(_app(const _Host(HelpContext.ride('#PRL1A2B3C4D'))));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final pill = find.byKey(const Key('ride-id-pill'));
    expect(pill, findsOneWidget);
    expect(find.descendant(of: pill, matching: find.text('Ride ID')), findsOneWidget);
    expect(find.descendant(of: pill, matching: find.text('#PRL1A2B3C4D')), findsOneWidget);
    final deco = tester.widget<Container>(pill).decoration! as ShapeDecoration;
    expect((deco.shape as StadiumBorder).side.width, 1);
    expect(find.text('Lost item on a trip'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('support-whatsapp')));
    await tester.tap(find.byKey(const Key('support-whatsapp')));
    await tester.pump();
    expect(_launched.single.queryParameters['text'], contains('#PRL1A2B3C4D'));
  });

  testWidgets('activeRide: compact sheet with unreachable, helpline and 112 (no articles)', (tester) async {
    _tall(tester);
    var unreachable = 0;
    await tester.pumpWidget(_app(_Host(const HelpContext.activeRide('r1'), onUnreachable: () => unreachable++)));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(ActiveRideHelpSheet), findsOneWidget);
    expect(find.byType(SupportPage), findsNothing);
    await tester.tap(find.byKey(const Key('active-help-helpline')));
    await tester.pump();
    expect(_launched.last.toString(), 'tel:+919876543210');
    await tester.tap(find.byKey(const Key('active-help-emergency')));
    await tester.pump();
    expect(_launched.last.toString(), 'tel:112');
    await tester.tap(find.byKey(const Key('active-help-unreachable')));
    await tester.pumpAndSettle();
    expect(unreachable, 1);
    expect(find.byType(ActiveRideHelpSheet), findsNothing);
  });

  testWidgets('activeRide hides Customer unreachable when the trip cannot be cancelled', (tester) async {
    _tall(tester);
    await tester.pumpWidget(_app(const _Host(HelpContext.activeRide('r1'))));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('active-help-unreachable')), findsNothing);
    expect(find.byKey(const Key('active-help-helpline')), findsOneWidget);
  });

  testWidgets('no configured helpline: Call shows "unavailable" instead of dialling a built-in number', (tester) async {
    _tall(tester);
    SharedPreferences.setMockInitialValues({});
    final empty = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(empty)],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const _Host(HelpContext.preLogin()),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('support-call')));
    await tester.pump();
    expect(_launched, isEmpty);
    expect(find.textContaining("Couldn't open the dialer"), findsOneWidget);
  });

  testWidgets('Telugu + dark: active ride sheet and ride support page render without overflow', (tester) async {
    tester.view.physicalSize = const Size(320 * 2, 640 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    for (final h in const <HelpContext>[HelpContext.activeRide('r1'), HelpContext.ride('#PRL1A2B3C4D'), HelpContext.kyc()]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_app(_Host(h, onUnreachable: () {}), theme: PrilaTheme.dark(), locale: const Locale('te')));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
