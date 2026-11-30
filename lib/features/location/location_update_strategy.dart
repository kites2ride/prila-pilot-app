import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:pilot/features/rides/data/ride_repository.dart';

/// The pilot's one live GPS stream, used while Online or on an active ride.
///
/// - Android: a foreground service with an ongoing notification, so the OS keeps GPS alive when the
///   pilot switches to Google Maps for navigation (a plain stream is throttled / killed there).
/// - iOS: background location updates with the system indicator.
/// - A 3 s heartbeat re-sends the last fix when `distanceFilter` is holding events back (stopped at
///   a light), and asks for a fresh fix if the stream has been silent for a while.
/// The server finds the pilot's active ride itself and forwards each ping to the rider.
class LocationUpdateStrategy {
  LocationUpdateStrategy(
    this._repo, {
    this.intervalSec = 3,
    this.distanceM = 5,
    this.notificationTitle = 'Prila Pilot',
    this.notificationText = 'Sharing your live location for rides',
  });

  final PilotRideRepository _repo;
  final int intervalSec;
  final int distanceM;
  final String notificationTitle;
  final String notificationText;

  StreamSubscription<Position>? _sub;
  Timer? _heartbeat;
  Position? _last;
  DateTime _lastSentAt = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastFixAt = DateTime.fromMillisecondsSinceEpoch(0);
  var _sending = false;

  bool get running => _sub != null;

  LocationSettings _settings() {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return AndroidSettings(
          accuracy: LocationAccuracy.bestForNavigation,
          distanceFilter: distanceM,
          intervalDuration: Duration(seconds: intervalSec),
          foregroundNotificationConfig: ForegroundNotificationConfig(
            notificationTitle: notificationTitle,
            notificationText: notificationText,
            enableWakeLock: true,
            setOngoing: true,
          ),
        );
      case TargetPlatform.iOS:
        return AppleSettings(
          accuracy: LocationAccuracy.bestForNavigation,
          activityType: ActivityType.automotiveNavigation,
          distanceFilter: distanceM,
          pauseLocationUpdatesAutomatically: false,
          showBackgroundLocationIndicator: true,
          allowBackgroundLocationUpdates: true,
        );
      default:
        return LocationSettings(
          accuracy: LocationAccuracy.bestForNavigation,
          distanceFilter: distanceM,
        );
    }
  }

  /// Idempotent: calling it while already running does nothing (never two streams).
  Future<void> start() async {
    if (running) return;
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      await Geolocator.requestPermission();
    }

    _sub = Geolocator.getPositionStream(locationSettings: _settings()).listen(
      (pos) {
        _last = pos;
        _lastFixAt = DateTime.now();
        unawaited(_send(pos));
      },
      onError: (Object e) => debugPrint('[PILOT_GPS] stream error: $e'),
    );

    _heartbeat = Timer.periodic(Duration(seconds: intervalSec), (_) => _beat());
    debugPrint('[PILOT_GPS] stream started (every ${intervalSec}s / ${distanceM}m)');
  }

  Future<void> _beat() async {
    final now = DateTime.now();
    if (now.difference(_lastSentAt) < Duration(seconds: intervalSec)) return;
    var pos = _last;
    // Stream silent for a while (not just standing still): ask the OS for a fresh fix.
    if (pos == null || now.difference(_lastFixAt) > Duration(seconds: intervalSec * 3)) {
      try {
        pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 5),
          ),
        );
        _last = pos;
        _lastFixAt = DateTime.now();
      } catch (_) {
        // keep the last known fix
      }
    }
    if (pos != null) await _send(pos);
  }

  Future<void> _send(Position pos) async {
    if (_sending) return; // never queue old points behind a slow request
    _sending = true;
    _lastSentAt = DateTime.now();
    try {
      await _repo.updateLocation(
        lat: pos.latitude,
        lng: pos.longitude,
        headingDeg: pos.heading >= 0 ? pos.heading : null,
        speedMps: pos.speed >= 0 ? pos.speed : null,
      );
      debugPrint(
        '[PILOT_GPS] emitted ${pos.latitude.toStringAsFixed(5)}, ${pos.longitude.toStringAsFixed(5)} '
        'heading=${pos.heading.toStringAsFixed(0)} speed=${pos.speed.toStringAsFixed(1)}',
      );
    } catch (e) {
      debugPrint('[PILOT_GPS] send failed: $e');
    } finally {
      _sending = false;
    }
  }

  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
    _heartbeat?.cancel();
    _heartbeat = null;
    _last = null;
  }
}
