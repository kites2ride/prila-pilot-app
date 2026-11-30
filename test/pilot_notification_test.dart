import 'package:flutter_test/flutter_test.dart';
import 'package:pilot/features/push/pilot_notification_service.dart';

void main() {
  group('offer expiry', () {
    final now = DateTime.utc(2026, 11, 27, 10, 0, 0);

    test('time left on a live offer is positive', () {
      final data = {'expiresAt': '2026-11-27T10:00:22.000Z'};
      expect(remainingOfferMs(data, now: now), 22000);
    });

    test('an expired or malformed offer never rings', () {
      expect(remainingOfferMs({'expiresAt': '2026-11-27T09:59:59.000Z'}, now: now), lessThanOrEqualTo(0));
      expect(remainingOfferMs({'expiresAt': 'nope'}, now: now), 0);
      expect(remainingOfferMs({}, now: now), 0);
    });
  });

  group('deep links', () {
    test('ride, earnings, kyc and home', () {
      expect(pilotRouteFromData({'deepLink': 'prilapilot://ride/r1'}), '/ride/r1');
      expect(pilotRouteFromData({'deepLink': 'prilapilot://earnings'}), '/wallet');
      expect(pilotRouteFromData({'deepLink': 'prilapilot://kyc'}), '/kyc-review');
      expect(pilotRouteFromData({'deepLink': 'prilapilot://home'}), '/home');
    });

    test('ride events fall back to the ride id; ring / dismiss never navigate', () {
      expect(pilotRouteFromData({'type': 'RIDE_ROUTE_UPDATED', 'rideId': 'r2'}), '/ride/r2');
      expect(pilotRouteFromData({'type': 'INCOMING_RIDE_REQUEST', 'rideId': 'r2'}), isNull);
      expect(pilotRouteFromData({'type': 'RIDE_REQUEST_DISMISS', 'rideId': 'r2'}), isNull);
      expect(pilotRouteFromData({}), isNull);
    });
  });
}
