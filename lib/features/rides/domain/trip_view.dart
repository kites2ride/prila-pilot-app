import 'package:google_maps_flutter/google_maps_flutter.dart';

/// What the pilot should be doing right now, derived from the ride status.
enum TripStage {
  /// Accepted, riding to the pickup point.
  toPickup,

  /// At the pickup, waiting for the rider's OTP.
  atPickup,

  /// Rider on board, riding to the drop.
  onTrip,

  /// Completed / cancelled / unknown — nothing left to do on this screen.
  done;

  static TripStage fromStatus(String? status) => switch (status) {
        'pilot_assigned' || 'pilot_arriving' => TripStage.toPickup,
        'pilot_arrived' => TripStage.atPickup,
        'in_progress' => TripStage.onTrip,
        _ => TripStage.done,
      };

  /// Where the Navigate button should take the pilot.
  bool get headsToDrop => this == TripStage.onTrip;
}

/// Reads a ride place `{ name, address, location: { type: 'Point', coordinates: [lng, lat] } }`.
LatLng? placeLatLng(Object? place) {
  if (place is! Map) return null;
  final loc = place['location'];
  if (loc is! Map) return null;
  final c = loc['coordinates'];
  if (c is! List || c.length < 2) return null;
  final lng = (c[0] as num?)?.toDouble();
  final lat = (c[1] as num?)?.toDouble();
  if (lat == null || lng == null || lat.abs() > 90 || lng.abs() > 180) return null;
  return LatLng(lat, lng);
}

String placeName(Object? place, String fallback) {
  if (place is! Map) return fallback;
  final name = place['name']?.toString().trim();
  if (name != null && name.isNotEmpty) return name;
  final address = cleanAddress(place['address']?.toString());
  return address.isNotEmpty ? address : fallback;
}

final _plusCode = RegExp(r'^\s*[23456789CFGHJMPQRVWX]{4,8}\+[23456789CFGHJMPQRVWX]{2,3}\b[,\s]*');

/// Google "plus codes" (e.g. `693V+VRX`) sometimes prefix geocoded addresses; drivers can't use them.
String cleanAddress(String? address) => (address ?? '').replaceFirst(_plusCode, '').trim();

/// Bike and parcel run on two-wheelers; auto / logistics use car routing.
bool isTwoWheeler(String? serviceType) => serviceType == 'bike' || serviceType == 'parcel';

/// Turn-by-turn links handed to the phone's maps app (no Google API cost to Prila).
/// Tried in order; the first one the phone can open wins.
abstract final class NavLinks {
  static String _ll(LatLng p) => '${p.latitude.toStringAsFixed(6)},${p.longitude.toStringAsFixed(6)}';

  /// Android: Google Maps navigation intent (starts driving mode directly).
  /// mode=l is two-wheeler (available in India), d is driving.
  static Uri androidGoogleNav(LatLng to, {required bool twoWheeler}) =>
      Uri.parse('google.navigation:q=${_ll(to)}&mode=${twoWheeler ? 'l' : 'd'}');

  /// iOS: Google Maps app, if installed.
  static Uri iosGoogleMaps(LatLng to) =>
      Uri.parse('comgooglemaps://?daddr=${_ll(to)}&directionsmode=driving');

  /// iOS fallback: Apple Maps (always installed).
  static Uri appleMaps(LatLng to) => Uri.parse('https://maps.apple.com/?daddr=${_ll(to)}&dirflg=d');

  /// Last resort on any platform: Google Maps in the browser / app link.
  static Uri web(LatLng to, {required bool twoWheeler}) => Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=${_ll(to)}'
        '&travelmode=${twoWheeler ? 'two-wheeler' : 'driving'}',
      );

  static List<Uri> forPlatform(LatLng to, {required bool ios, required bool twoWheeler}) => ios
      ? [iosGoogleMaps(to), appleMaps(to), web(to, twoWheeler: twoWheeler)]
      : [androidGoogleNav(to, twoWheeler: twoWheeler), web(to, twoWheeler: twoWheeler)];
}

/// "1.2 km" / "350 m" — rounded for quick reading.
String formatDistance(double meters) {
  if (meters < 1000) return '${(meters / 10).round() * 10} m';
  return '${(meters / 1000).toStringAsFixed(1)} km';
}
