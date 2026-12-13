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

  group('route + date', () {
    test('plus code, pincode and country are trimmed', () {
      expect(
        reviewPlace('693V+VRX Hanamkonda, Telangana 506001, India'),
        'Hanamkonda, Telangana',
      );
      expect(
        reviewRoute('Kazipet', '693V+VRX Hanamkonda 506001'),
        'Kazipet → Hanamkonda',
      );
      expect(reviewRoute('Kazipet', null), 'Kazipet');
      expect(reviewRoute(null, null), '');
    });

    test('date formats ISO, ignores junk', () {
      expect(reviewWhen('2026-12-13T10:05:00'), isNotNull);
      expect(reviewWhen(null), isNull);
      expect(reviewWhen('nope'), isNull);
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
