import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pilot/core/notifications/pilot_gps_alert_service.dart';

/// What the pilot should be told about GPS right now.
enum GpsWarning {
  none,

  /// Online and idle, GPS (or permission) is off: going Offline when the grace period ends.
  graceOnline,

  /// Trip running, GPS off: the trip is never dropped, only warned about.
  activeRide,
}

/// Decides what happens when GPS goes off while the strategy is tracking.
///
/// - Online & idle: warn, start a [grace] timer, then call [goOffline] when it ends.
/// - Active trip: warn only, never go Offline.
/// - Offline & no trip: the strategy is stopped, so this never hears anything (silent).
///
/// No UI and no platform calls: notifications go through [alerts], the banner reads [warning].
class GpsWatchdog {
  GpsWatchdog({
    required this.alerts,
    required this.isOnline,
    required this.hasActiveRide,
    required this.goOffline,
    this.grace = const Duration(seconds: 45),
  });

  final GpsAlerts alerts;
  final bool Function() isOnline;
  final bool Function() hasActiveRide;

  /// Switch the pilot Offline on the server and stop tracking.
  final Future<void> Function() goOffline;
  final Duration grace;

  final warning = ValueNotifier<GpsWarning>(GpsWarning.none);
  Timer? _timer;

  bool get graceRunning => _timer != null;

  void onGpsDisabled() {
    if (hasActiveRide()) return _warnActiveRide();
    if (!isOnline()) return; // Offline & idle: stay silent
    if (warning.value == GpsWarning.graceOnline) return; // already counting down
    warning.value = GpsWarning.graceOnline;
    unawaited(alerts.show(GpsAlertKind.graceWarning));
    _timer?.cancel();
    _timer = Timer(grace, _expire);
  }

  void onGpsEnabled() => reset();

  /// Permission revoked: nothing the pilot can fix by waiting, so skip the grace on an idle pilot.
  void onPermissionLost() {
    if (hasActiveRide()) return _warnActiveRide();
    if (!isOnline()) return;
    _timer?.cancel();
    _timer = null;
    unawaited(_expire());
  }

  void _warnActiveRide() {
    _timer?.cancel();
    _timer = null;
    if (warning.value == GpsWarning.activeRide) return;
    warning.value = GpsWarning.activeRide;
    unawaited(alerts.show(GpsAlertKind.activeRide));
  }

  Future<void> _expire() async {
    _timer = null;
    if (hasActiveRide()) return _warnActiveRide(); // a trip started during the countdown
    if (!isOnline()) {
      await reset();
      return;
    }
    warning.value = GpsWarning.none;
    try {
      await goOffline();
    } finally {
      // After goOffline, so the shell's manual-offline cleanup cannot wipe this message.
      await alerts.show(GpsAlertKind.autoOffline);
    }
  }

  /// GPS is back, or the pilot went Offline by choice / the trip ended: clear timer, banner, notification.
  Future<void> reset() async {
    _timer?.cancel();
    _timer = null;
    final had = warning.value != GpsWarning.none;
    warning.value = GpsWarning.none;
    if (had) await alerts.clear();
  }

  /// Manual Go Offline / Go Online: clears any old "You are now Offline" message too.
  Future<void> clearAlert() async {
    _timer?.cancel();
    _timer = null;
    warning.value = GpsWarning.none;
    await alerts.clear();
  }

  void dispose() {
    _timer?.cancel();
    warning.dispose();
  }
}
