import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pilot/core/router/app_router.dart';
import 'package:pilot/core/config/bootstrap_provider.dart';
import 'package:pilot/features/push/data/devices_repository.dart';
import 'package:pilot/features/push/topic_subscription.dart';
import 'package:pilot/features/push/pilot_notification_service.dart';
import 'package:pilot/features/push/ride_alarm_service.dart';
import 'package:pilot/features/push/ride_alert_sound.dart';
import 'package:pilot/features/rides/application/pilot_ride_session.dart';

var _listenersWired = false;

/// Optional FCM — no-ops when Firebase platform config files are missing.
Future<void> bootstrapPush(WidgetRef ref) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    await registerRideRequestChannel();
    final messaging = FirebaseMessaging.instance;
    final settings = await messaging.requestPermission();
    final granted = settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
    await ref.read(devicesRepositoryProvider).syncPermissions(
          notificationPermission: granted ? 'granted' : 'denied',
        );
    if (!granted) {
      await ref.read(topicSubscriptionProvider).clear(); // permission off: leave the city topic
      return;
    }
    final token = await messaging.getToken();
    if (token == null || token.isEmpty) return;
    final platform = Platform.isIOS ? 'ios' : 'android';
    String? version;
    try {
      version = (await PackageInfo.fromPlatform()).version;
    } catch (_) {}
    final devices = ref.read(devicesRepositoryProvider);
    await devices.registerNotificationToken(token: token, platform: platform, appVersion: version);
    await syncCityTopic(ref.read(topicSubscriptionProvider), () => ref.read(bootstrapProvider).valueOrNull?.cityTopic);

    if (_listenersWired) return;
    _listenersWired = true;
    final router = ref.read(appRouterProvider);
    void open(Map<String, dynamic> data) {
      final route = pilotRouteFromData(data);
      if (route != null) router.push(route);
    }

    await initPilotNotifications(onTap: open);
    // Killed / background pushes (incoming ride alert + dismiss) are drawn by this top-level handler.
    FirebaseMessaging.onBackgroundMessage(pilotFirebaseMessagingBackgroundHandler);
    messaging.onTokenRefresh.listen(
      (t) => devices.registerNotificationToken(token: t, platform: platform, appVersion: version),
    );
    FirebaseMessaging.onMessage.listen((m) {
      switch (m.data['type']) {
        case 'INCOMING_RIDE_REQUEST':
          // App open: ring now rather than waiting for the next 2 s offer poll. Same idempotent
          // service as the poll, so the two triggers never double-start the audio.
          if (ref.read(pilotOnlineProvider) && remainingOfferMs(m.data) > 0) {
            ref.read(rideAlarmServiceProvider).start();
          }
        case 'RIDE_REQUEST_DISMISS':
          cancelIncomingRideAlert(m.data['rideId']?.toString());
          ref.read(rideAlarmServiceProvider).stop(); // customer cancelled / taken by another pilot
        default:
          showPilotNotification(m);
      }
    });
    FirebaseMessaging.onMessageOpenedApp.listen((m) => open(m.data));
    final initial = await messaging.getInitialMessage();
    if (initial != null) open(initial.data);
  } catch (e) {
    if (kDebugMode) {
      debugPrint('FCM skipped (add google-services / plist later): $e');
    }
  }
}

/// Subscribes to the city topic from bootstrap. Called after login/bootstrap and whenever the city changes.
Future<void> syncCityTopic(TopicSubscription subs, String? Function() topic) async {
  try {
    await subs.sync(topic()); // null while bootstrap loads: the listener re-syncs when it lands
  } catch (_) {
    // Offline or bootstrap not ready: the next bootstrap retries.
  }
}
