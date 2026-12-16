import 'package:dio/dio.dart';
import 'package:pilot/features/push/topic_subscription.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pilot/core/network/api_client.dart';
import 'package:pilot/core/storage/secure_store.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) =>
      AuthRepository(ref.watch(dioProvider), ref.watch(secureStoreProvider)),
);

class AuthRepository {
  AuthRepository(this._dio, this._store);

  final Dio _dio;
  final SecureStore _store;

  Future<String?> requestOtp(String phone) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/auth/otp/request',
        data: {'phone': phone, 'app': 'pilot'},
      );
      return res.data?['debugCode'] as String?;
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> verifyOtp(String phone, String code) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/auth/otp/verify',
        data: {'phone': phone, 'app': 'pilot', 'code': code},
      );
      final data = res.data ?? {};
      await _store.write(
        SecureStore.accessTokenKey,
        data['accessToken'] as String,
      );
      await _store.write(
        SecureStore.refreshTokenKey,
        data['refreshToken'] as String,
      );
      await _store.write(SecureStore.phoneKey, phone);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<bool> hasSession() async {
    final token = await _store.read(SecureStore.accessTokenKey);
    return token != null && token.isNotEmpty;
  }

  /// Removes this phone's push token first (needs the session), then clears it.
  Future<void> logout() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        await _dio.delete<Map<String, dynamic>>(
          '/notifications/token',
          data: {'token': token},
        );
      }
    } catch (_) {
      // FCM not configured / offline: logging out must never fail because of push
    }
    // Stop city pushes for whoever signs in next on this phone (non-fatal, never blocks logout).
    await TopicSubscription(_store).clear();
    await _store.clearSession();
  }
}

/// Phone saved at sign-in (null for sessions created before this was stored).
final pilotPhoneProvider = FutureProvider.autoDispose<String?>(
  (ref) => ref.watch(secureStoreProvider).read(SecureStore.phoneKey),
);

final authSessionProvider = FutureProvider<bool>((ref) {
  return ref.watch(authRepositoryProvider).hasSession();
});
