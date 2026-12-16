import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Native incoming-ride alarm (Android `MainActivity.kt`, iOS `AppDelegate.swift`).
///
/// Android loops the chime on the ALARM stream at full volume (so Silent / low volume still rings);
/// iOS plays it on a `.playback` audio session (so the Ring/Silent switch is ignored).
///
/// Every trigger source (offer poll, foreground FCM) and every stop trigger (accept, decline,
/// countdown expiry, customer cancel, going Offline) goes through this one object. [_isRinging]
/// makes start/stop idempotent, so two triggers for the same request never start the native player
/// twice (which on Android would overwrite the saved alarm volume with the boosted one).
class RideAlarmService {
  RideAlarmService({MethodChannel? channel, TargetPlatform? platform})
      : _channel = channel ?? const MethodChannel(channelName),
        _platform = platform;

  static const channelName = 'com.prila.pilot/ride_alarm';
  static final instance = RideAlarmService();

  final MethodChannel _channel;
  final TargetPlatform? _platform;
  bool _isRinging = false;

  bool get isRinging => _isRinging;
  TargetPlatform get platform => _platform ?? defaultTargetPlatform;
  bool get isAndroid => platform == TargetPlatform.android;
  bool get isIOS => platform == TargetPlatform.iOS;

  /// Starts ringing. A no-op while already ringing.
  Future<void> start() async {
    if (_isRinging) return;
    _isRinging = true; // set before the await: a second trigger in the same tick must see it
    try {
      await _channel.invokeMethod<void>('startRideAlarm');
    } catch (e) {
      // No native side (tests, background isolate, desktop): the next trigger may try again.
      _isRinging = false;
      if (kDebugMode) debugPrint('Ride alarm start failed: $e');
    }
  }

  /// Single rule for the live offer: ring while the Pilot is Online with an unanswered offer
  /// (`searching`); stop for everything else — accepted, declined, expired, cancelled by the
  /// customer, taken by another pilot, or the Pilot going Offline.
  Future<void> syncWithOffer({required bool online, required String? offerStatus}) =>
      online && offerStatus == 'searching' ? start() : stop();

  /// Stops ringing. A no-op when nothing is ringing.
  Future<void> stop() async {
    if (!_isRinging) return;
    _isRinging = false;
    try {
      await _channel.invokeMethod<void>('stopRideAlarm');
    } catch (e) {
      if (kDebugMode) debugPrint('Ride alarm stop failed: $e');
    }
  }

  /// Android: may the app override Do Not Disturb? Other platforms (and errors) report true so no
  /// banner is shown where nothing can be done.
  Future<bool> hasDndAccess() async {
    if (!isAndroid) return true;
    try {
      return await _channel.invokeMethod<bool>('hasDndAccess') ?? true;
    } catch (_) {
      return true;
    }
  }

  /// Android: opens the system "Do Not Disturb access" screen.
  Future<void> requestDndAccess() async {
    if (!isAndroid) return;
    try {
      await _channel.invokeMethod<void>('requestDndAccess');
    } catch (_) {}
  }

  /// iOS: current output volume, 0.0–1.0. Null when unknown (other platforms, errors).
  Future<double?> getOutputVolume() async {
    if (!isIOS) return null;
    try {
      return await _channel.invokeMethod<double>('getOutputVolume');
    } catch (_) {
      return null;
    }
  }
}

final rideAlarmServiceProvider = Provider<RideAlarmService>((ref) => RideAlarmService.instance);
