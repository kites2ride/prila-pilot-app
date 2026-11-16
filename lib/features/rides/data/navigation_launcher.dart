import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:pilot/features/rides/domain/trip_view.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens turn-by-turn in the phone's maps app: Google Maps first, Apple Maps on
/// iPhone, the browser last. Returns false if nothing could be opened.
Future<bool> openNavigation(LatLng to, {required bool twoWheeler}) async {
  final links = NavLinks.forPlatform(
    to,
    ios: defaultTargetPlatform == TargetPlatform.iOS,
    twoWheeler: twoWheeler,
  );
  for (final uri in links) {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return true;
    } catch (_) {
      // No app for this scheme — try the next link.
    }
  }
  return false;
}

/// The pilot's own position for "x km to pickup" and camera fitting. Starts from
/// the OS's last known fix (instant, free) then follows movement. Null until known
/// or if location is off — callers simply hide the distance.
final pilotPositionProvider = StreamProvider.autoDispose<LatLng?>((ref) async* {
  LatLng? toLatLng(Position? p) => p == null ? null : LatLng(p.latitude, p.longitude);
  try {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      yield null;
      return;
    }
    yield toLatLng(await Geolocator.getLastKnownPosition());
    yield* Geolocator.getPositionStream(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 25),
    ).map(toLatLng);
  } catch (_) {
    yield null;
  }
});
