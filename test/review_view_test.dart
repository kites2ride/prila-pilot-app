import 'package:flutter_test/flutter_test.dart';
import 'package:pilot/features/account/domain/pilot_profile_view.dart';
import 'package:pilot/features/money/domain/review_view.dart';
import 'package:pilot/l10n/app_localizations_en.dart';
import 'package:pilot/l10n/app_localizations_te.dart';

void main() {
  final en = AppLocalizationsEn();
  final te = AppLocalizationsTe();

  group('reviewTagLabel', () {
    test('known keys are localised', () {
      expect(reviewTagLabel(en, 'on_time'), 'On time');
      expect(reviewTagLabel(en, 'clean_vehicle'), 'Clean vehicle');
      expect(reviewTagLabel(en, 'asked_extra_money'), 'Asked extra money');
      expect(reviewTagLabel(te, 'on_time'), 'సమయానికి');
    });

    test('unknown keys: underscores become spaces, Title case', () {
      expect(reviewTagLabel(en, 'great_conversation'), 'Great conversation');
      expect(reviewTagLabel(en, 'SMELLS-nice'), 'Smells nice');
      expect(reviewTagLabel(en, ''), '');
    });

    test('tone drives chip tint', () {
      expect(reviewTagTone('on_time'), ReviewTagTone.positive);
      expect(reviewTagTone('late'), ReviewTagTone.negative);
      expect(reviewTagTone('something_new'), ReviewTagTone.neutral);
    });
  });

  test('service pill label is capitalised and localised', () {
    expect(reviewServiceLabel(en, 'bike'), 'Bike');
    expect(reviewServiceLabel(en, 'auto'), 'Auto');
    expect(reviewServiceLabel(en, 'parcel'), 'Parcel');
    expect(reviewServiceLabel(te, 'bike'), 'బైక్');
    expect(reviewServiceLabel(en, null), '');
  });

  test('reviews summary copy is natural', () {
    expect(en.reviewsBasedOn(1), 'Based on 1 review');
    expect(en.reviewsBasedOn(12), 'Based on 12 reviews');
  });

  group('breakdown + compliments', () {
    test('server breakdown wins and always has five keys', () {
      final b = reviewBreakdown({'5': 100, '4': 20, '1': 6}, const []);
      expect(b.keys.toList(), [5, 4, 3, 2, 1]);
      expect(b[5], 100);
      expect(b[3], 0);
    });

    test('falls back to counting loaded items', () {
      final b = reviewBreakdown(null, [
        {'rating': 5},
        {'rating': 5},
        {'rating': 2},
        'junk',
      ]);
      expect(b[5], 2);
      expect(b[2], 1);
    });

    test('compliments: positive only, biggest first', () {
      final c = reviewCompliments(
        {'on_time': 40, 'polite': 55, 'rude': 9, 'safe': 0},
        const [],
      );
      expect(c.map((e) => e.key), ['polite', 'on_time']);
      expect(c.first.value, 55);
    });

    test('compliments fall back to item tags', () {
      final c = reviewCompliments(null, [
        {'tags': ['on_time', 'late']},
        {'tags': ['on_time']},
      ]);
      expect(c.single.key, 'on_time');
      expect(c.single.value, 2);
    });

    test('new copy exists in EN and TE', () {
      expect(en.reviewsRatedTrips(126), 'Based on 126 rated trips');
      expect(en.reviewsComplimentsTitle, 'Rider compliments');
      expect(te.reviewsComplimentsTitle, isNotEmpty);
      expect(te.reviewsRatedTrips(126), isNot(en.reviewsRatedTrips(126)));
    });
  });

  group('pilot profile helpers', () {
    test('first name and initials', () {
      expect(pilotFirstName('  Sai Krishna '), 'Sai');
      expect(pilotFirstName(''), isNull);
      expect(pilotFirstName(null), isNull);
      expect(pilotInitials('Sai Krishna Reddy'), 'SK');
      expect(pilotInitials('ravi'), 'R');
      expect(pilotInitials(null), '');
    });

    test('vehicle line and phone', () {
      expect(vehicleLine(en, 'bike', 'ap39al3466'), 'Bike · AP39AL3466');
      expect(vehicleLine(en, null, 'AP39AL3466'), 'AP39AL3466');
      expect(vehicleLine(en, null, null), '');
      expect(formatPilotPhone('+919876543210'), '+91 98765 43210');
      expect(formatPilotPhone('9876543210'), '+91 98765 43210');
    });

    test('only incomplete / pending / rejected KYC link anywhere', () {
      expect(KycBadge.of('approved').route, isNull);
      expect(KycBadge.of('not_started').route, '/kyc');
      expect(KycBadge.of('pending').route, '/kyc-review');
      expect(KycBadge.of('rejected').route, '/kyc-review');
    });
  });
}
