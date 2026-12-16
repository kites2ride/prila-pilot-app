import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pilot/core/errors/app_failure.dart';
import 'package:pilot/core/network/api_client.dart';

final pilotRideRepositoryProvider = Provider<PilotRideRepository>(
  (ref) => PilotRideRepository(ref.watch(dioProvider)),
);

class PilotRideRepository {
  PilotRideRepository(this._dio);
  final Dio _dio;

  Future<void> setOnline({required bool online, required double lat, required double lng}) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/pilot/online',
        data: {'online': online, 'lat': lat, 'lng': lng},
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }

  /// Prila Shakthi preferences (verified women pilots only; the server enforces it).
  Future<void> setShakthiPreferences({bool? onlyMode, bool? allowDaytimeParcels}) async {
    try {
      await _dio.patch<Map<String, dynamic>>(
        '/pilot/shakthi-preferences',
        data: {
          if (onlyMode != null) 'shakthiOnlyMode': onlyMode,
          if (allowDaytimeParcels != null) 'shakthiAllowDaytimeParcels': allowDaytimeParcels,
        },
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> updateLocation({
    required double lat,
    required double lng,
    double? headingDeg,
    double? speedMps,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/pilot/location',
        data: {
          'lat': lat,
          'lng': lng,
          if (headingDeg != null && headingDeg.isFinite) 'headingDeg': headingDeg.clamp(0, 360),
          if (speedMps != null && speedMps.isFinite) 'speedMps': speedMps,
        },
      );
      if (kDebugMode && res.data?['ok'] == false) {
        debugPrint('[pilot/location] rejected: ${res.data?['reason']}');
      }
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<List<Map<String, dynamic>>> offers() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/pilot/rides/offers');
      final items = res.data?['items'] as List? ?? [];
      return items.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList();
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<Map<String, dynamic>?> active() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/pilot/rides/active');
      return res.data?['ride'] as Map<String, dynamic>?;
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<Map<String, dynamic>> get(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/pilot/rides/$id');
      return res.data ?? {};
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<Map<String, dynamic>> accept(String id, String idempotencyKey) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/pilot/rides/$id/accept',
        data: {'idempotencyKey': idempotencyKey},
      );
      return res.data ?? {};
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> skip(String id) async {
    try {
      await _dio.post<Map<String, dynamic>>('/pilot/rides/$id/skip', data: {});
    } catch (e) {
      throw mapDioError(e);
    }
  }

  /// [lat]/[lng] let the server check the 150 m pickup geofence; with no fix both are omitted and
  /// the server falls back to the pilot's last reported location.
  Future<Map<String, dynamic>> arrived(String id, {double? lat, double? lng}) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/pilot/rides/$id/arrived',
        data: {if (lat != null && lng != null) ...{'lat': lat, 'lng': lng}},
      );
      return res.data ?? {};
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<Map<String, dynamic>> start(String id, String otp, {bool? cashCollected}) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/pilot/rides/$id/start',
        data: {
          'otp': otp,
          'idempotencyKey': 'start-$id',
          'cashCollected': ?cashCollected,
        },
      );
      return res.data ?? {};
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<Map<String, dynamic>> complete(
    String id, {
    required bool collectedCash,
    String? notCollectedReason,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/pilot/rides/$id/complete',
        data: {
          'idempotencyKey': 'complete-$id',
          'collectedCash': collectedCash,
          'notCollectedReason': ?notCollectedReason,
        },
      );
      return res.data ?? {};
    } catch (e) {
      throw mapDioError(e);
    }
  }

  /// Before the trip starts. The server re-searches another pilot for the rider
  /// (except sender_refused_payment, which ends a parcel request).
  Future<Map<String, dynamic>> cancel(String id, String reasonCode, {String? reasonText}) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/pilot/rides/$id/cancel',
        data: {
          'reasonCode': reasonCode,
          if (reasonText != null && reasonText.trim().isNotEmpty) 'reasonText': reasonText.trim(),
        },
      );
      return res.data ?? {};
    } catch (e) {
      throw mapDioError(e);
    }
  }

  /// Rate the rider. The server only accepts this after the ride is completed.
  Future<void> rate(String id, int rating, {List<String> tags = const []}) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/pilot/rides/$id/rate',
        data: {'rating': rating, 'tags': tags},
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }

  /// Parcel sender's phone (assigned pilot, active parcel only).
  Future<String> senderPhone(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/pilot/rides/$id/sender-contact');
      final phone = res.data?['phone'] as String?;
      if (phone == null || phone.isEmpty) throw const ServerFailure('Sender number not available');
      return phone;
    } catch (e) {
      throw mapDioError(e);
    }
  }
}
