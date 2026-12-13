import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Which GPS-off message to show. One notification id, so each replaces the last.
enum GpsAlertKind { graceWarning, autoOffline, activeRide }

abstract class GpsAlerts {
  Future<void> show(GpsAlertKind kind);

  /// Remove the GPS notification (GPS is back, or the pilot went Offline by choice).
  Future<void> clear();
}

typedef GpsAlertCopy = ({String title, String body}) Function(GpsAlertKind kind);

const gpsAlertChannelId = 'prila_pilot_gps_alerts';
const gpsAlertNotificationId = 9001;

/// Local (not FCM) alerts for GPS-off while Online / on a trip. Copy comes from the caller so it
/// follows the app language. Needs `initPilotNotifications()` to have run (the app does it at start).
class LocalGpsAlerts implements GpsAlerts {
  LocalGpsAlerts({required this.copy, FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final GpsAlertCopy copy;
  final FlutterLocalNotificationsPlugin _plugin;
  var _channelReady = false;

  @override
  Future<void> show(GpsAlertKind kind) async {
    try {
      if (!_channelReady) {
        await _plugin
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
            ?.createNotificationChannel(
              const AndroidNotificationChannel(
                gpsAlertChannelId,
                'GPS alerts',
                description: 'Warns when location is turned off while you are Online or on a trip',
                importance: Importance.high,
              ),
            );
        _channelReady = true;
      }
      final c = copy(kind);
      await _plugin.show(
        gpsAlertNotificationId,
        c.title,
        c.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            gpsAlertChannelId,
            'GPS alerts',
            importance: Importance.high,
            priority: Priority.high,
            icon: 'ic_stat_prila',
            // The warning stays until GPS is back; the final "Offline" message is dismissible.
            ongoing: kind != GpsAlertKind.autoOffline,
            autoCancel: kind == GpsAlertKind.autoOffline,
            category: AndroidNotificationCategory.status,
          ),
          iOS: const DarwinNotificationDetails(presentAlert: true, presentSound: true),
        ),
      );
    } catch (e) {
      debugPrint('[PILOT_GPS] alert skipped: $e');
    }
  }

  @override
  Future<void> clear() async {
    try {
      await _plugin.cancel(gpsAlertNotificationId);
    } catch (_) {}
  }
}
