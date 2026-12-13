import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:pilot/core/maps/geo.dart';
import 'package:pilot/features/rides/domain/trip_view.dart';

void main() {
  group('TripStage', () {
    test('maps every live ride status to one instruction', () {
      expect(TripStage.fromStatus('pilot_assigned'), TripStage.toPickup);
      expect(TripStage.fromStatus('pilot_arriving'), TripStage.toPickup);
      expect(TripStage.fromStatus('pilot_arrived'), TripStage.atPickup);
      expect(TripStage.fromStatus('in_progress'), TripStage.onTrip);
      for (final s in ['completed', 'paid', 'cancelled_by_rider', 'cancelled_by_system', null, 'weird']) {
        expect(TripStage.fromStatus(s), TripStage.done, reason: '$s');
      }
    });
    test('navigate goes to pickup until the rider is on board', () {
      expect(TripStage.toPickup.headsToDrop, isFalse);
      expect(TripStage.atPickup.headsToDrop, isFalse);
      expect(TripStage.onTrip.headsToDrop, isTrue);
    });
  });

  group('placeLatLng', () {
    test('reads GeoJSON [lng, lat] the server sends', () {
      final p = placeLatLng({
        'name': 'Kazipet Junction',
        'location': {
          'type': 'Point',
          'coordinates': [79.5133, 17.9757],
        },
      });
      expect(p, const LatLng(17.9757, 79.5133));
    });
    test('missing or broken location → null, never a crash', () {
      expect(placeLatLng(null), isNull);
      expect(placeLatLng({'name': 'x'}), isNull);
      expect(
        placeLatLng({
          'location': {
            'coordinates': [79.5],
          },
        }),
        isNull,
      );
      expect(
        placeLatLng({
          'location': {
            'coordinates': [200, 17],
          },
        }),
        isNull,
      );
    });
    test('placeName falls back to address, then label', () {
      expect(placeName({'name': ' ', 'address': 'Hanamkonda'}, 'Pickup'), 'Hanamkonda');
      expect(placeName(null, 'Pickup'), 'Pickup');
    });
  });

  group('NavLinks', () {
    const to = LatLng(17.9757, 79.5133);
    test('Android: Google Maps turn-by-turn, two-wheeler for bike/parcel', () {
      final links = NavLinks.forPlatform(to, ios: false, twoWheeler: true);
      expect(links.first.toString(), 'google.navigation:q=17.975700,79.513300&mode=l');
      expect(NavLinks.androidGoogleNav(to, twoWheeler: false).toString(), endsWith('&mode=d'));
      expect(links.last.host, 'www.google.com');
    });
    test('iPhone: Google Maps app, then Apple Maps, then web', () {
      final links = NavLinks.forPlatform(to, ios: true, twoWheeler: false);
      expect(links.map((u) => u.scheme), ['comgooglemaps', 'https', 'https']);
      expect(links[1].host, 'maps.apple.com');
      expect(links[1].queryParameters['daddr'], '17.975700,79.513300');
      expect(links[2].queryParameters['travelmode'], 'driving');
    });
    test('service type picks the vehicle mode', () {
      expect(isTwoWheeler('bike'), isTrue);
      expect(isTwoWheeler('parcel'), isTrue);
      expect(isTwoWheeler('auto'), isFalse);
      expect(isTwoWheeler(null), isFalse);
    });
  });

  test('formatDistance is easy to read', () {
    expect(formatDistance(347), '350 m');
    expect(formatDistance(1234), '1.2 km');
    expect(formatDistance(Geo.distanceM(const LatLng(17.99, 79.55), const LatLng(18.0, 79.55))), '1.1 km');
  });

  test('stored route polyline decodes for the trip leg', () {
    expect(Geo.decodePolyline(r'_p~iF~ps|U_ulLnnqC_mqNvxq`@'), hasLength(3));
  });
}
