import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:pilot/features/location/location_gateway.dart';
import 'package:pilot/features/rides/data/ride_repository.dart';

/// The pilot's one live GPS stream, used while Online or on an active ride.
///
/// - Android: a foreground service with an ongoing notification, so the OS keeps GPS alive when the
///   pilot switches to Google Maps for navigation (a plain stream is throttled / killed there).
/// - iOS: background location updates with the system indicator.
/// - A 3 s heartbeat re-sends the last fix when `distanceFilter` is holding events back (stopped at
///   a light), and asks for a fresh fix if the stream has been silent for a while.
/// - GPS guard: while tracking it listens to the OS location-service status. When GPS or the permission
///   goes off, the position stream is cancelled and `_beat()` stops (a fused-location request with GPS
///   off makes Android pop its "turn on location" dialog, pulling the app out of Recents). Nothing here
///   opens Settings; `onGpsDisabled` / `onGpsEnabled` / `onPermissionLost` tell the UI, which decides.
/// - Freshness cap: a cached fix older than [maxFixAge] is never re-sent, so the server never mistakes
///   a frozen location for a live Online pilot.
/// The server finds the pilot's active ride itself and forwards each ping to the rider.
class LocationUpdateStrategy {
  LocationUpdateStrategy(
    this._repo, {
    this.intervalSec = 3,
    this.distanceM = 5,
    this.maxFixAge = const Duration(seconds: 40),
    this.notificationTitle = 'Prila Pilot',
    this.notificationText = 'Sharing your live location for rides',
    LocationGateway gateway = const GeolocatorGateway(),
    DateTime Function()? now,
    this.onGpsDisabled,
    this.onGpsEnabled,
    this.onPermissionLost,
  })  : _gw = gateway,
        _now = now ?? DateTime.now;

  final PilotRideRepository _repo;
  final LocationGateway _gw;
  final DateTime Function() _now;
  final int intervalSec;
  final int distanceM;
  final Duration maxFixAge;
  final String notificationTitle;
  final String notificationText;

  /// GPS switched off while tracking (stream already paused when this fires).
  final VoidCallback? onGpsDisabled;

  /// GPS back on (stream already restarted when this fires).
  final VoidCallback? onGpsEnabled;

  /// Location permission revoked while tracking.
  final VoidCallback? onPermissionLost;

  StreamSubscription<Position>? _sub;
  StreamSubscription<bool>? _statusSub;
  Timer? _heartbeat;
  Position? _last;
  late DateTime _lastSentAt = DateTime.fromMillisecondsSinceEpoch(0);
  late DateTime _lastFixAt = DateTime.fromMillisecondsSinceEpoch(0);
  var _sending = false;
  var _running = false;
  var _gpsOn = true;
  var _permissionOk = true;

  /// True from [start] until [stop], including while paused for GPS-off.
  bool get running => _running;

  /// GPS off or permission lost: stream detached, no pings sent.
  bool get paused => !_gpsOn || !_permissionOk;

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
  /// Permission is requested by the app's onboarding / Go Online flow, never from here.
  Future<void> start() async {
    if (_running) return;
    _running = true;
    _gpsOn = await _gw.isServiceEnabled();
    _permissionOk = await _gw.hasPermission();
    if (!_running) return; // stopped while we were checking

    // Listen to GPS on/off for as long as we track (a plain broadcast receiver: it never opens anything).
    _statusSub = _gw.serviceEnabledStream().listen(
      (on) => unawaited(_onServiceStatus(on)),
      onError: (Object e) => debugPrint('[PILOT_GPS] status error: $e'),
    );
    _heartbeat = Timer.periodic(Duration(seconds: intervalSec), (_) => unawaited(beat()));
    if (paused) {
      debugPrint('[PILOT_GPS] started paused (gps=$_gpsOn permission=$_permissionOk)');
      return;
    }
    _attachStream();
    debugPrint('[PILOT_GPS] stream started (every ${intervalSec}s / ${distanceM}m)');
  }

  void _attachStream() {
    if (_sub != null) return;
    _sub = _gw.positionStream(_settings()).listen(
      (pos) {
        _last = pos;
        _lastFixAt = _now();
        unawaited(_send(pos));
      },
      onError: (Object e) => debugPrint('[PILOT_GPS] stream error: $e'),
    );
  }

  Future<void> _detachStream() async {
    final sub = _sub;
    _sub = null;
    await sub?.cancel();
  }

  Future<void> _onServiceStatus(bool on) async {
    if (!_running || on == _gpsOn) return;
    _gpsOn = on;
    if (!on) {
      await _detachStream();
      onGpsDisabled?.call();
      return;
    }
    // GPS back: re-check the permission too, then resume.
    _permissionOk = await _gw.hasPermission();
    if (!_running) return;
    if (_permissionOk) {
      _attachStream();
      onGpsEnabled?.call();
    } else {
      onPermissionLost?.call();
    }
  }

  /// Silent re-check (app resumed, or before a refresh). Fires the same callbacks as the live
  /// listeners, never opens Settings or a dialog.
  Future<void> recheck() async {
    if (!_running) return;
    final gps = await _gw.isServiceEnabled();
    final perm = await _gw.hasPermission();
    if (!_running) return;
    if (gps != _gpsOn) {
      await _onServiceStatus(gps);
    }
    if (perm != _permissionOk) {
      _permissionOk = perm;
      if (!perm) {
        await _detachStream();
        onPermissionLost?.call();
      } else if (_gpsOn) {
        _attachStream();
        onGpsEnabled?.call();
      }
    }
  }

  /// One heartbeat tick. Public for tests.
  @visibleForTesting
  Future<void> beat() async {
    if (!_running) return;
    final now = _now();
    if (now.difference(_lastSentAt) < Duration(seconds: intervalSec)) return;

    // Paused means GPS or permission is off: no refresh, no re-send. Ask the OS (silently) whether that
    // changed, so a revoked permission is noticed even though no service-status event fires for it.
    if (paused) return;
    if (!await _gw.hasPermission()) {
      _permissionOk = false;
      await _detachStream();
      onPermissionLost?.call();
      return;
    }

    var pos = _last;
    // Stream silent for a while (not just standing still): ask the OS for a fresh fix, only with GPS on.
    if (pos == null || now.difference(_lastFixAt) > Duration(seconds: intervalSec * 3)) {
      try {
        if (await _gw.isServiceEnabled()) {
          pos = await _gw.currentPosition(
            const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 5)),
          );
          _last = pos;
          _lastFixAt = _now();
        }
      } catch (_) {
        // keep the last known fix, the freshness cap below decides if it is still usable
      }
    }
    // Freshness cap: never re-send a frozen fix.
    if (pos == null || _now().difference(_lastFixAt) > maxFixAge) return;
    if (paused) return; // GPS went off while we awaited
    await _send(pos);
  }

  Future<void> _send(Position pos) async {
    if (_sending) return; // never queue old points behind a slow request
    _sending = true;
    _lastSentAt = _now();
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
    _running = false;
    await _detachStream();
    await _statusSub?.cancel();
    _statusSub = null;
    _heartbeat?.cancel();
    _heartbeat = null;
    _last = null;
    _gpsOn = true;
    _permissionOk = true;
  }
}
