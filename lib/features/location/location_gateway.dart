import 'dart:async';

import 'package:geolocator/geolocator.dart';

/// The only door to the platform GPS. Tests swap it for a fake.
///
/// Rule: nothing here ever opens Settings or a system dialog by itself. Callers check
/// [isServiceEnabled] / [hasPermission] first and only call [openLocationSettings] from a user tap.
abstract class LocationGateway {
  Future<bool> isServiceEnabled();
  Future<bool> hasPermission();
  Stream<bool> serviceEnabledStream();
  Stream<Position> positionStream(LocationSettings settings);
  Future<Position> currentPosition(LocationSettings settings);
  Future<bool> openLocationSettings();
}

class GeolocatorGateway implements LocationGateway {
  const GeolocatorGateway();

  @override
  Future<bool> isServiceEnabled() => Geolocator.isLocationServiceEnabled();

  @override
  Future<bool> hasPermission() async {
    final p = await Geolocator.checkPermission();
    return p == LocationPermission.whileInUse || p == LocationPermission.always;
  }

  @override
  Stream<bool> serviceEnabledStream() =>
      Geolocator.getServiceStatusStream().map((s) => s == ServiceStatus.enabled);

  @override
  Stream<Position> positionStream(LocationSettings settings) =>
      Geolocator.getPositionStream(locationSettings: settings);

  @override
  Future<Position> currentPosition(LocationSettings settings) =>
      Geolocator.getCurrentPosition(locationSettings: settings);

  @override
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();
}
