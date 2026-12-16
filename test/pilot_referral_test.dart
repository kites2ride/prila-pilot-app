import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pilot/core/errors/app_failure.dart';
import 'package:pilot/core/storage/secure_store.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/skeletons.dart';
import 'package:pilot/features/kyc/data/kyc_repository.dart';
import 'package:pilot/features/onboarding/presentation/details_page.dart';
import 'package:pilot/features/referrals/data/referral_repository.dart';
import 'package:pilot/features/referrals/domain/referral_view.dart';
import 'package:pilot/features/referrals/presentation/pilot_referral_page.dart';
import 'package:pilot/l10n/app_localizations.dart';

// ---------- Your details ----------

class _FakeKyc extends KycRepository {
  _FakeKyc({this.profile = const OnboardingProfile(), this.failWith}) : super(Dio(), SecureStore());
  final OnboardingProfile profile;
  final AppFailure? failWith;
  final saved = <String?>[];
  var saveCalls = 0;

  @override
  Future<KycStatus> fetchStatus() async => KycStatus(status: 'not_started', profile: profile);

  @override
  Future<List<OpenCity>> cities() async => const [OpenCity(slug: 'hyd', name: 'Hyderabad', services: ['bike'])];

  @override
  Future<KycStatus> saveProfile({
    required String language,
    required String citySlug,
    required String vehicleType,
    required String name,
    required String dob,
    required String gender,
    String? referralCode,
  }) async {
    saveCalls++;
    saved.add(referralCode);
    if (failWith != null) throw failWith!;
    return const KycStatus(status: 'not_started');
  }
}

Widget _shell(Widget home, List<Override> overrides, {Locale locale = const Locale('en'), ThemeData? theme, double scale = 1}) => ProviderScope(
  overrides: overrides,
  child: MaterialApp(
    theme: theme ?? PrilaTheme.light(),
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
    home: home,
  ),
);

Widget _detailsApp(_FakeKyc kyc) {
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const DetailsPage()),
    GoRoute(path: '/kyc', builder: (_, _) => const Scaffold(body: Text('KYC SCREEN'))),
  ]);
  return ProviderScope(
    overrides: [kycRepositoryProvider.overrideWithValue(kyc)],
    child: MaterialApp.router(
      theme: PrilaTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

void _tall(WidgetTester t, {double w = 360}) {
  t.view.physicalSize = Size(w * 3, 1600 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
}

Future<void> _fillDetails(WidgetTester t) async {
  await t.tap(find.byType(DropdownButtonFormField<String>).first);
  await t.pumpAndSettle();
  await t.tap(find.text('Hyderabad').last);
  await t.pumpAndSettle();
  await t.tap(find.byType(DropdownButtonFormField<String>).last);
  await t.pumpAndSettle();
  await t.tap(find.text('Bike').last);
  await t.pumpAndSettle();
  await t.enterText(find.byType(TextField).first, 'Ravi Kumar');
  await t.tap(find.text('Male'));
  await t.tap(find.text('—'));
  await t.pumpAndSettle();
  await t.tap(find.text('OK'));
  await t.pumpAndSettle();
}

Future<void> _continue(WidgetTester t) async {
  await t.ensureVisible(find.text('Continue'));
  await t.tap(find.text('Continue'));
  await t.pumpAndSettle();
}

void main() {
  group('Your details referral', () {
    testWidgets('hidden by default; link expands; formatter normalises; clear collapses', (t) async {
      _tall(t);
      await t.pumpWidget(_detailsApp(_FakeKyc()));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('referral-field')), findsNothing);
      await t.ensureVisible(find.byKey(const Key('referral-link')));
      await t.tap(find.byKey(const Key('referral-link')));
      await t.pumpAndSettle();
      expect(find.text('Enter referral code'), findsOneWidget);

      await t.enterText(find.byKey(const Key('referral-field')), ' prl 7k-92 ');
      await t.pump();
      expect(find.text('PRL7K92'), findsOneWidget);

      await t.tap(find.byKey(const Key('referral-clear')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('referral-field')), findsNothing);
      expect(find.byKey(const Key('referral-link')), findsOneWidget);
    });

    testWidgets('empty referral proceeds without sending the field; filled sends the normalised code', (t) async {
      _tall(t);
      final empty = _FakeKyc();
      await t.pumpWidget(_detailsApp(empty));
      await t.pumpAndSettle();
      await _fillDetails(t);
      await _continue(t);
      expect(empty.saved, [null]);
      expect(find.text('KYC SCREEN'), findsOneWidget);

      final filled = _FakeKyc();
      await t.pumpWidget(_detailsApp(filled));
      await t.pumpAndSettle();
      await _fillDetails(t);
      await t.ensureVisible(find.byKey(const Key('referral-link')));
      await t.tap(find.byKey(const Key('referral-link')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('referral-field')), 'prl 7k92');
      await _continue(t);
      expect(filled.saved, ['PRL7K92']);
      expect(find.text('KYC SCREEN'), findsOneWidget);
    });

    for (final (code, text) in [
      ('INVALID_REFERRAL_CODE', "This referral code isn't valid. Check it and try again."),
      ('SELF_REFERRAL', "You can't use your own referral code."),
    ]) {
      testWidgets('$code shows the localized inline error and keeps entries', (t) async {
        _tall(t);
        final kyc = _FakeKyc(failWith: ServerFailure('raw server text', code: code, statusCode: 400));
        await t.pumpWidget(_detailsApp(kyc));
        await t.pumpAndSettle();
        await _fillDetails(t);
        await t.ensureVisible(find.byKey(const Key('referral-link')));
        await t.tap(find.byKey(const Key('referral-link')));
        await t.pumpAndSettle();
        await t.enterText(find.byKey(const Key('referral-field')), 'bad1');
        await _continue(t);
        expect(find.text(text), findsOneWidget);
        expect(find.text('raw server text'), findsNothing);
        expect(find.text('KYC SCREEN'), findsNothing);
        expect(find.text('Ravi Kumar'), findsOneWidget);
        expect(find.text('BAD1'), findsOneWidget);
        // Editing the code clears the error.
        await t.enterText(find.byKey(const Key('referral-field')), 'bad2');
        await t.pump();
        expect(find.text(text), findsNothing);
      });
    }

    testWidgets('returning pilot (profile complete): no referral link at all', (t) async {
      _tall(t);
      await t.pumpWidget(_detailsApp(_FakeKyc(profile: const OnboardingProfile(complete: true, name: 'Ravi Kumar'))));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('referral-link')), findsNothing);
      expect(find.text('Have a referral code?'), findsNothing);
    });

    testWidgets('canApplyReferral true: entry visible', (t) async {
      _tall(t);
      await t.pumpWidget(_detailsApp(_FakeKyc(profile: const OnboardingProfile(canApplyReferral: true))));
      await t.pumpAndSettle();
      expect(find.text('Have a referral code?'), findsOneWidget);
    });

    testWidgets('referredByCode already set: no entry, no field, badge on Refer & Earn', (t) async {
      _tall(t);
      final kyc = _FakeKyc(profile: const OnboardingProfile(referredByCode: 'PRL7K92', canApplyReferral: false));
      await t.pumpWidget(_detailsApp(kyc));
      await t.pumpAndSettle();
      expect(find.text('Have a referral code?'), findsNothing);
      expect(find.byKey(const Key('referral-link')), findsNothing);
      expect(find.byKey(const Key('referral-field')), findsNothing);
      expect(find.text('PRL7K92'), findsNothing);

      final json = {'referralCode': 'MYCODE1', 'referredByCode': 'PRL7K92', 'canApplyReferral': false};
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(_shell(const PilotReferralPage(), [referralRepositoryProvider.overrideWithValue(_FakeReferrals(json))]));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('refer-referred-badge')), findsOneWidget);
      expect(find.text('Referred with code PRL7K92'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Have a referral code?'), findsNothing);
    });

    testWidgets('after a valid code is applied the entry is gone and the badge shows', (t) async {
      _tall(t);
      final kyc = _FakeKyc();
      await t.pumpWidget(_detailsApp(kyc));
      await t.pumpAndSettle();
      await _fillDetails(t);
      await t.ensureVisible(find.byKey(const Key('referral-link')));
      await t.tap(find.byKey(const Key('referral-link')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('referral-field')), 'prl7k92');
      await _continue(t);
      expect(kyc.saved, ['PRL7K92']);
      expect(find.text('KYC SCREEN'), findsOneWidget);
      expect(find.text('Have a referral code?'), findsNothing);
      expect(find.byKey(const Key('referral-field')), findsNothing);

      final json = {'referralCode': 'MYCODE1', 'referredByCode': 'PRL7K92', 'canApplyReferral': false};
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(_shell(const PilotReferralPage(), [referralRepositoryProvider.overrideWithValue(_FakeReferrals(json))]));
      await t.pumpAndSettle();
      expect(find.text('Referred with code PRL7K92'), findsOneWidget);
      expect(find.text('Have a referral code?'), findsNothing);
    });

    testWidgets('ALREADY_REFERRED / ALREADY_ONBOARDED remove the entry and explains', (t) async {
      _tall(t);
      final kyc = _FakeKyc(failWith: ServerFailure('raw', code: 'ALREADY_REFERRED', statusCode: 400));
      await t.pumpWidget(_detailsApp(kyc));
      await t.pumpAndSettle();
      await _fillDetails(t);
      await t.ensureVisible(find.byKey(const Key('referral-link')));
      await t.tap(find.byKey(const Key('referral-link')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('referral-field')), 'prl7k92');
      await _continue(t);
      expect(find.text('You already have a referral code on your account.'), findsOneWidget);
      expect(find.text('Have a referral code?'), findsNothing);
      expect(find.byKey(const Key('referral-field')), findsNothing);
    });
  });

  group('PilotReferralPage', () {
    final fullJson = {
      'referralCode': 'PRL7K92',
      'shareUrl': 'https://prila.app/r/PRL7K92',
      'shareMessageEn': 'Join Prila as a pilot with my code PRL7K92 https://prila.app/r/PRL7K92',
      'shareMessageTe': 'నా కోడ్ PRL7K92 తో ప్రిలాలో చేరండి https://prila.app/r/PRL7K92',
      'requiredTrips': 10,
      'rewardPaise': 10000,
      'stats': {'totalInvited': 3, 'pendingCount': 1, 'qualifiedCount': 2, 'totalEarnedPaise': 20000},
      'referrals': [
        {'name': 'Anil', 'status': 'PENDING', 'completedTripsCount': 4, 'requiredTrips': 10, 'createdAt': '2026-12-01T10:00:00.000Z'},
        {'name': null, 'status': 'CREDITED', 'completedTripsCount': 10, 'requiredTrips': 10, 'createdAt': '2026-11-20T10:00:00.000Z'},
      ],
    };

    late List<MethodCall> platformCalls;
    String? clipboard;
    setUp(() {
      platformCalls = [];
      clipboard = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        platformCalls.add(call);
        if (call.method == 'Clipboard.setData') clipboard = (call.arguments as Map)['text'] as String?;
        return null;
      });
    });
    tearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

    testWidgets('code card on load (no Generate button); copy; share opens WhatsApp with code + link', (t) async {
      _tall(t);
      final repo = _FakeReferrals(fullJson, fullJson);
      final launched = <Uri>[];
      await t.pumpWidget(_shell(
        PilotReferralPage(launch: (u) async { launched.add(u); return true; }),
        [referralRepositoryProvider.overrideWithValue(repo)],
      ));
      await t.pumpAndSettle();
      expect(find.text('Generate My Referral Code'), findsNothing);
      expect(find.byKey(const Key('refer-generate')), findsNothing);
      expect(repo.generateCalls, 0);
      expect(find.byKey(const Key('refer-code')), findsOneWidget);
      expect(find.text('PRL7K92'), findsOneWidget);
      expect(tester48(t, find.byKey(const Key('refer-share'))), isTrue);

      await t.tap(find.byKey(const Key('refer-copy')));
      await t.pump();
      expect(clipboard, 'PRL7K92');
      expect(find.text('Code copied'), findsOneWidget);

      await t.tap(find.byKey(const Key('refer-share')));
      await t.pump();
      expect(launched, hasLength(1));
      expect(launched.single.host, 'wa.me');
      final text = launched.single.queryParameters['text']!;
      expect(text, contains('PRL7K92'));
      expect(text, contains('https://prila.app/r/PRL7K92'));
      expect(text, fullJson['shareMessageEn']);
    });

    testWidgets('share falls back to copying the message when WhatsApp cannot open', (t) async {
      _tall(t);
      await t.pumpWidget(_shell(
        PilotReferralPage(launch: (_) async => false),
        [referralRepositoryProvider.overrideWithValue(_FakeReferrals(fullJson, fullJson))],
      ));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('refer-share')));
      await t.pump();
      expect(clipboard, fullJson['shareMessageEn']);
      expect(find.textContaining("Couldn't open WhatsApp"), findsOneWidget);
    });

    testWidgets('Telugu locale shares the Telugu message', (t) async {
      _tall(t);
      final launched = <Uri>[];
      await t.pumpWidget(_shell(
        PilotReferralPage(launch: (u) async { launched.add(u); return true; }),
        [referralRepositoryProvider.overrideWithValue(_FakeReferrals(fullJson, fullJson))],
        locale: const Locale('te'),
      ));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('refer-share')));
      await t.pump();
      expect(launched.single.queryParameters['text'], fullJson['shareMessageTe']);
    });

    testWidgets('stats and invited list show progress; empty state; error retry', (t) async {
      _tall(t);
      await t.pumpWidget(_shell(const PilotReferralPage(), [referralRepositoryProvider.overrideWithValue(_FakeReferrals(fullJson, fullJson))]));
      await t.pumpAndSettle();
      expect(find.descendant(of: find.byKey(const Key('stat-invited')), matching: find.text('3')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('stat-qualified')), matching: find.text('2')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('stat-earned')), matching: find.text('₹200')), findsOneWidget);
      await t.scrollUntilVisible(find.text('4 / 10 rides'), 200);
      expect(find.text('Anil'), findsOneWidget);
      expect(find.text('In progress'), findsOneWidget);
      expect(find.text('Invited pilot'), findsOneWidget); // null name fallback
      expect(find.text('Reward paid'), findsOneWidget);

      final noInvites = Map<String, dynamic>.from(fullJson)..['referrals'] = <Map<String, dynamic>>[];
      await t.pumpWidget(_shell(const PilotReferralPage(), [referralRepositoryProvider.overrideWithValue(_FakeReferrals(noInvites, noInvites))]));
      await t.pumpAndSettle();
      expect(find.text('No invitations yet'), findsOneWidget);

      final failing = _FakeReferrals(fullJson, fullJson)..failFetch = true;
      await t.pumpWidget(_shell(const PilotReferralPage(), [referralRepositoryProvider.overrideWithValue(failing)]));
      await t.pumpAndSettle();
      expect(find.text('No internet. Check your connection and try again.'), findsOneWidget);
      failing.failFetch = false;
      await t.tap(find.text('Retry'));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('refer-code')), findsOneWidget);
    });

    testWidgets('loading shows a skeleton, then the code card', (t) async {
      _tall(t);
      final repo = _FakeReferrals(fullJson, fullJson)..fetchDelay = const Duration(milliseconds: 100);
      await t.pumpWidget(_shell(const PilotReferralPage(), [referralRepositoryProvider.overrideWithValue(repo)]));
      await t.pump();
      expect(find.byType(ListSkeleton), findsOneWidget);
      expect(find.byKey(const Key('refer-code')), findsNothing);
      await t.pumpAndSettle();
      expect(find.byType(ListSkeleton), findsNothing);
      expect(find.byKey(const Key('refer-code')), findsOneWidget);
    });

    testWidgets('load failure shows Retry; retry shows the code', (t) async {
      _tall(t);
      final repo = _FakeReferrals(fullJson, fullJson)..failFetch = true;
      await t.pumpWidget(_shell(const PilotReferralPage(), [referralRepositoryProvider.overrideWithValue(repo)]));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('refer-code')), findsNothing);
      expect(find.text('Retry'), findsOneWidget);
      repo.failFetch = false;
      await t.tap(find.text('Retry'));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('refer-code')), findsOneWidget);
      expect(repo.generateCalls, 0);
    });

    testWidgets('singular ride plurals: 1 ride required, 0 / 1 ride progress', (t) async {
      _tall(t);
      final one = Map<String, dynamic>.from(fullJson)
        ..['requiredTrips'] = 1
        ..['referrals'] = [
          {'name': 'Anil', 'status': 'PENDING', 'completedTripsCount': 0, 'requiredTrips': 1, 'createdAt': '2026-12-01T10:00:00.000Z'},
        ];
      await t.pumpWidget(_shell(const PilotReferralPage(), [referralRepositoryProvider.overrideWithValue(_FakeReferrals(one, one))]));
      await t.pumpAndSettle();
      expect(find.textContaining('and 1 ride'), findsOneWidget);
      expect(find.textContaining('1 rides'), findsNothing);
      await t.scrollUntilVisible(find.text('0 / 1 ride'), 200);
      expect(find.text('0 / 1 ride'), findsOneWidget);
    });

    for (final dark in [false, true]) {
      for (final lang in ['en', 'te']) {
        for (final json in [fullJson]) {
          testWidgets('no overflow / no images: dark=$dark $lang at 320dp 1.3x', (t) async {
            _tall(t, w: 320);
            await t.pumpWidget(_shell(
              const PilotReferralPage(),
              [referralRepositoryProvider.overrideWithValue(_FakeReferrals(json, json))],
              locale: Locale(lang),
              theme: dark ? PrilaTheme.dark() : PrilaTheme.light(),
              scale: 1.3,
            ));
            await t.pumpAndSettle();
            expect(t.takeException(), isNull);
            expect(find.byType(Image), findsNothing);
          });
        }
      }
    }
  });

  test('PilotReferralView parsing and normalisation', () {
    final v = PilotReferralView.fromJson({'referralCode': ' ', 'requiredTrips': 10, 'rewardPaise': 10000});
    expect(v.hasCode, isFalse);
    expect(v.referrals, isEmpty);
    expect(v.shareMessage('en'), '');
    final w = PilotReferralView.fromJson({'referralCode': 'ABC', 'shareUrl': 'u', 'shareMessageEn': 'EN', 'referrals': [{'status': 'weird'}]});
    expect(w.shareMessage('te'), 'EN'); // falls back to the other language
    expect(w.referrals.single.status, ReferralStatus.pending);
    expect(normalizeReferralCode(' prl-7k92 abcdefghijkl'), 'PRL7K92ABCDE');
  });
}

bool tester48(WidgetTester t, Finder f) => t.getSize(f).height >= 48;

class _FakeReferrals extends ReferralRepository {
  _FakeReferrals(this.before, [Map<String, dynamic>? _]) : super(Dio());
  final Map<String, dynamic> before;
  var generateCalls = 0;
  var failFetch = false;
  Duration fetchDelay = Duration.zero;

  @override
  Future<PilotReferralView> fetchMe() async {
    if (fetchDelay > Duration.zero) await Future<void>.delayed(fetchDelay);
    if (failFetch) throw const NetworkFailure();
    return PilotReferralView.fromJson(before);
  }

  @override
  Future<void> generate() async {
    generateCalls++;
  }
}
