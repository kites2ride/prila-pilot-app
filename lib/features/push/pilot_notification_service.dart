import 'dart:convert';

import 'dart:ui' show Color;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Versioned Android channels. Must match the channel ids the backend sends in FCM payloads.
abstract final class PilotChannels {
  /// Alarm-grade channel (a channel's sound/usage is fixed once created, hence the new versioned id).
  static const incoming = 'prila_ride_requests_alarm_v1';
  static const incomingLegacy = 'prila_pilot_incoming_v1';
  static const duty = 'prila_pilot_duty_v1';
  static const trips = 'prila_pilot_trips_v1';
  static const chat = 'prila_pilot_chat_v1';
  static const account = 'prila_pilot_account_v1';
}

/// Bundled in `android/app/src/main/res/raw/` (and kept by keep.xml). Same file the existing
/// foreground ring uses; swap in a dedicated `prila_ride_alert` file by changing this name AND the
/// channel id (a channel's sound is fixed once created).
const pilotRideAlertSound = 'ride_request';
const _smallIcon = 'ic_stat_prila';

final _plugin = FlutterLocalNotificationsPlugin();
var _ready = false;

typedef PilotNotificationTap = void Function(Map<String, dynamic> data);

Future<void> initPilotNotifications({PilotNotificationTap? onTap}) async {
  if (_ready) return;
  const android = AndroidInitializationSettings(_smallIcon);
  const ios = DarwinInitializationSettings(
    requestAlertPermission: false,
    requestBadgePermission: false,
    requestSoundPermission: false,
  );
  await _plugin.initialize(
    const InitializationSettings(android: android, iOS: ios),
    onDidReceiveNotificationResponse: (r) {
      final data = _decode(r.payload);
      if (data != null) onTap?.call(data);
    },
    onDidReceiveBackgroundNotificationResponse: pilotNotificationTapBackground,
  );
  final impl = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  await impl?.deleteNotificationChannel(PilotChannels.incomingLegacy);
  await impl?.createNotificationChannel(
    AndroidNotificationChannel(
      PilotChannels.incoming,
      'Incoming Ride Requests',
      description: 'Loud alert for new ride requests',
      importance: Importance.max,
      sound: const RawResourceAndroidNotificationSound(pilotRideAlertSound),
      playSound: true,
      enableVibration: true,
      vibrationPattern: Int64List.fromList([0, 600, 300, 600, 300, 600]),
      enableLights: true,
      audioAttributesUsage: AudioAttributesUsage.alarm,
    ),
  );
  for (final c in const [
    AndroidNotificationChannel(
      PilotChannels.duty,
      'Online Duty Status',
      description: "You're online and waiting for rides",
      importance: Importance.low,
      playSound: false,
      enableVibration: false,
    ),
    AndroidNotificationChannel(
      PilotChannels.trips,
      'Trip Alerts & Cancellations',
      description: 'Cancellations and route changes',
      importance: Importance.high,
    ),
    AndroidNotificationChannel(
      PilotChannels.chat,
      'Rider Messages',
      description: 'Messages from riders',
      importance: Importance.high,
    ),
    AndroidNotificationChannel(
      PilotChannels.account,
      'KYC, Earnings & Updates',
      description: 'Document review, payouts and news',
    ),
  ]) {
    await impl?.createNotificationChannel(c);
  }
  _ready = true;
}

@pragma('vm:entry-point')
void pilotNotificationTapBackground(NotificationResponse response) {
  // Tapping opens the app; the home screen then shows the live offer.
}

Map<String, dynamic>? _decode(String? payload) {
  if (payload == null || payload.isEmpty) return null;
  try {
    final v = jsonDecode(payload);
    return v is Map ? v.cast<String, dynamic>() : null;
  } catch (_) {
    return null;
  }
}

/// Top-level FCM handler (background + killed). Register once Firebase is initialised.
@pragma('vm:entry-point')
Future<void> pilotFirebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) await Firebase.initializeApp();
    await initPilotNotifications();
    switch (message.data['type']) {
      case 'INCOMING_RIDE_REQUEST':
        // Background isolate: the native MethodChannel alarm is not reachable here, so the
        // insistent alarm-channel notification (FLAG_INSISTENT) is what rings until acted upon.
        await showIncomingRideAlert(message.data);
      case 'RIDE_REQUEST_DISMISS':
        await cancelIncomingRideAlert(message.data['rideId']?.toString());
      default:
        if (message.notification == null) await showPilotNotification(message);
    }
  } catch (e) {
    if (kDebugMode) debugPrint('[PUSH] pilot background handler: $e');
  }
}

int _idFor(String rideId) => rideId.hashCode;

/// Milliseconds left on an offer; <= 0 means it expired and must never ring.
int remainingOfferMs(Map<String, dynamic> data, {DateTime? now}) {
  final exp = DateTime.tryParse('${data['expiresAt']}');
  if (exp == null) return 0;
  return exp.difference(now ?? DateTime.now()).inMilliseconds;
}

/// Ringing, full-screen alert for a new ride request that disappears by itself when the offer ends.
Future<void> showIncomingRideAlert(Map<String, dynamic> data) async {
  final rideId = data['rideId']?.toString();
  if (rideId == null || rideId.isEmpty) return;
  final remaining = remainingOfferMs(data);
  if (remaining <= 0) return; // stale request: never ring late
  final service = _capitalise(data['serviceType']?.toString() ?? 'ride');
  final fare = data['fareText']?.toString() ?? '₹${data['fare'] ?? ''}';
  final pickup = data['pickupDistText']?.toString() ?? '';
  final drop = data['dropName']?.toString() ?? '';
  await _plugin.show(
    _idFor(rideId),
    'New $service • $fare',
    [if (pickup.isNotEmpty) '$pickup pickup', if (drop.isNotEmpty) '→ $drop'].join(' '),
    NotificationDetails(
      android: AndroidNotificationDetails(
        PilotChannels.incoming,
        'Incoming Ride Requests',
        icon: _smallIcon,
        color: const Color(0xFF6D28D9),
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.alarm,
        fullScreenIntent: true,
        ongoing: true,
        autoCancel: false,
        timeoutAfter: remaining,
        playSound: true,
        sound: const RawResourceAndroidNotificationSound(pilotRideAlertSound),
        audioAttributesUsage: AudioAttributesUsage.alarm,
        enableVibration: true,
        vibrationPattern: Int64List.fromList([0, 600, 300, 600, 300, 600]),
        enableLights: true,
        additionalFlags: Int32List.fromList([4]), // FLAG_INSISTENT: keep ringing until handled
        actions: const [
          AndroidNotificationAction('accept', 'Accept', showsUserInterface: true),
          AndroidNotificationAction('skip', 'Skip', showsUserInterface: true),
        ],
      ),
      iOS: const DarwinNotificationDetails(
        presentSound: true,
        sound: 'ride_request.wav', // bundled in the Runner target; Time Sensitive breaks through Focus / DND
        interruptionLevel: InterruptionLevel.timeSensitive,
      ),
    ),
    payload: jsonEncode(data),
  );
}

/// Accepted by another pilot / cancelled / timed out: stop ringing now.
Future<void> cancelIncomingRideAlert(String? rideId) async {
  if (rideId == null || rideId.isEmpty) return;
  await _plugin.cancel(_idFor(rideId));
}

/// Generic local notification (foreground pushes and data-only non-ride events).
Future<void> showPilotNotification(RemoteMessage message) async {
  final d = message.data;
  final rawTitle = (message.notification?.title ?? d['title']?.toString() ?? '').trim();
  final body = (message.notification?.body ?? d['body']?.toString() ?? '').trim();
  // Never draw a blank app-name notification for a technical / data-only push.
  if (rawTitle.isEmpty && body.isEmpty) return;
  final title = rawTitle.isEmpty ? 'Prila Pilot' : rawTitle;
  final channel = switch (d['type']) {
    'CHAT_MESSAGE_PILOT' => PilotChannels.chat,
    'KYC_APPROVED' || 'KYC_REJECTED' || 'PAYOUT_SETTLED' || 'PROMO_REIMBURSED' || 'CAMPAIGN' => PilotChannels.account,
    _ => PilotChannels.trips,
  };
  await _plugin.show(
    message.hashCode,
    title,
    body,
    NotificationDetails(
      android: AndroidNotificationDetails(
        channel,
        channel == PilotChannels.chat
            ? 'Rider Messages'
            : channel == PilotChannels.account
            ? 'KYC, Earnings & Updates'
            : 'Trip Alerts & Cancellations',
        icon: _smallIcon,
        color: const Color(0xFF6D28D9),
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(body),
      ),
      iOS: const DarwinNotificationDetails(),
    ),
    payload: jsonEncode(d),
  );
}

/// `prilapilot://ride/<id>`, `earnings`, `kyc`, `home` → go_router path (null = stay put).
String? pilotRouteFromData(Map<String, dynamic> data) {
  final raw = data['deepLink']?.toString();
  if (raw != null && raw.isNotEmpty) {
    final uri = Uri.tryParse(raw);
    if (uri != null) {
      switch (uri.host) {
        case 'ride':
          if (uri.pathSegments.isNotEmpty) return '/ride/${uri.pathSegments.first}';
        case 'earnings':
        case 'wallet':
          return '/wallet';
        case 'kyc':
          return '/kyc-review';
        case 'home':
          return '/home';
      }
    }
  }
  final rideId = data['rideId']?.toString();
  final type = data['type']?.toString() ?? '';
  if (rideId != null && rideId.isNotEmpty && type.startsWith('RIDE_') && type != 'INCOMING_RIDE_REQUEST' && type != 'RIDE_REQUEST_DISMISS') {
    return '/ride/$rideId';
  }
  return null;
}

String _capitalise(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
