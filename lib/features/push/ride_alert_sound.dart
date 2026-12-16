import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Must match RIDE_REQUEST_SOUND in the backend (push/devices.ts).
const rideRequestChannelId = 'ride_requests_v2';

/// Android: create the channel that plays res/raw/ride_request.wav for background pushes.
/// (A channel's sound is fixed once created — change the id to change the sound.)
Future<void> registerRideRequestChannel() async {
  try {
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            rideRequestChannelId,
            'Ride requests',
            description: 'New ride requests from riders',
            importance: Importance.max,
            sound: RawResourceAndroidNotificationSound('ride_request'),
            playSound: true,
          ),
        );
  } catch (e) {
    if (kDebugMode) debugPrint('Ride channel skipped: $e');
  }
}
