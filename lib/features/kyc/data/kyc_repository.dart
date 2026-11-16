import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pilot/core/network/api_client.dart';
import 'package:pilot/core/storage/secure_store.dart';

final kycRepositoryProvider = Provider<KycRepository>(
  (ref) => KycRepository(ref.watch(dioProvider), ref.watch(secureStoreProvider)),
);

/// Latest KYC state from the server (GET /pilot/kyc). Auto-disposed so each screen
/// that watches it gets a fresh read.
final kycStatusProvider = FutureProvider.autoDispose<KycStatus>(
  (ref) => ref.watch(kycRepositoryProvider).fetchStatus(),
);

class KycStatus {
  const KycStatus({
    required this.status,
    this.rejectReason,
    this.rejectedDocs = const [],
    this.submittedAt,
    this.name,
    this.vehicleType,
    this.vehicleNumber,
    this.uploadedDocs = const [],
  });

  /// not_started | pending | approved | rejected
  final String status;
  final String? rejectReason;
  final List<String> rejectedDocs;
  final DateTime? submittedAt;
  final String? name;
  final String? vehicleType;
  final String? vehicleNumber;
  final List<String> uploadedDocs;

  bool get isApproved => status == 'approved';
  bool get isPending => status == 'pending';
  bool get isRejected => status == 'rejected';

  factory KycStatus.fromJson(Map<String, dynamic> j) => KycStatus(
        status: j['status'] as String? ?? 'not_started',
        rejectReason: j['rejectReason'] as String?,
        rejectedDocs: ((j['rejectedDocs'] as List?) ?? const []).map((e) => e.toString()).toList(),
        submittedAt: DateTime.tryParse(j['submittedAt']?.toString() ?? '')?.toLocal(),
        name: j['name'] as String?,
        vehicleType: j['vehicleType'] as String?,
        vehicleNumber: j['vehicleNumber'] as String?,
        uploadedDocs: ((j['uploadedDocs'] as List?) ?? const []).map((e) => e.toString()).toList(),
      );
}

/// KYC lives on the server. Locally we keep only:
///  - the last known status word (so the router can decide a screen without a network call);
///  - the private storage keys of files this pilot uploaded (useless without a signed link),
///    so a re-application after rejection only needs the rejected documents again.
class KycRepository {
  KycRepository(this._dio, this._store);
  final Dio _dio;
  final SecureStore _store;

  static const statusKey = 'kyc_status';

  static const allowedTypes = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
    'pdf': 'application/pdf',
  };

  /// Cached status for routing; refreshed by [fetchStatus].
  Future<String> cachedStatus() async => (await _store.read(statusKey)) ?? 'not_started';

  Future<KycStatus> fetchStatus() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/pilot/kyc');
      final s = KycStatus.fromJson(res.data ?? const {});
      await _store.write(statusKey, s.status);
      return s;
    } catch (e) {
      throw mapDioError(e);
    }
  }

  /// Presign (folder "kyc" → server puts it under `kyc/<pilotId>/`), PUT the bytes,
  /// return the private storage key.
  Future<String> uploadDocument({required File file}) async {
    final ext = file.path.split('.').last.toLowerCase();
    final contentType = allowedTypes[ext] ?? 'image/jpeg';
    try {
      final presign = await _dio.post<Map<String, dynamic>>(
        '/uploads/presign',
        data: {'folder': 'kyc', 'contentType': contentType, 'extension': allowedTypes.containsKey(ext) ? ext : 'jpg'},
      );
      final data = presign.data ?? {};
      final uploadUrl = data['uploadUrl'] as String?;
      final key = data['key'] as String?;
      if (uploadUrl == null || key == null) throw StateError('Presign failed');
      final bytes = await file.readAsBytes();
      await Dio().put<void>(
        uploadUrl,
        data: Stream.fromIterable([bytes]),
        options: Options(
          headers: {
            Headers.contentTypeHeader: contentType,
            Headers.contentLengthHeader: bytes.length,
          },
        ),
      );
      return key;
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<KycStatus> submit({
    required String name,
    required String vehicleType,
    required String vehicleNumber,
    required Map<String, String> documents,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/pilot/kyc',
        data: {
          'name': name,
          'vehicleType': vehicleType,
          'vehicleNumber': vehicleNumber,
          'documents': documents,
        },
      );
      final s = KycStatus.fromJson(res.data ?? const {});
      await _store.write(statusKey, s.status);
      return s;
    } catch (e) {
      throw mapDioError(e);
    }
  }
}
