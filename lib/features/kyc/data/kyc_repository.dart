import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pilot/core/network/api_client.dart';
import 'package:pilot/core/storage/secure_store.dart';

final kycRepositoryProvider = Provider<KycRepository>(
  (ref) =>
      KycRepository(ref.watch(dioProvider), ref.watch(secureStoreProvider)),
);

/// Latest KYC state from the server (GET /pilot/kyc). Auto-disposed so each screen
/// that watches it gets a fresh read.
final kycStatusProvider = FutureProvider.autoDispose<KycStatus>(
  (ref) => ref.watch(kycRepositoryProvider).fetchStatus(),
);

/// Bumped when a background status refresh lands, so the router re-checks its guards
/// (a revoked approval moves the pilot off Home with a redirect, never a stacked push).
final kycSyncTickProvider = StateProvider<int>((ref) => 0);

final openCitiesProvider = FutureProvider.autoDispose<List<OpenCity>>(
  (ref) => ref.watch(kycRepositoryProvider).cities(),
);

final payoutProvider = FutureProvider.autoDispose<PayoutSummary>(
  (ref) => ref.watch(kycRepositoryProvider).payout(),
);

class OpenCity {
  const OpenCity({
    required this.slug,
    required this.name,
    required this.services,
  });
  final String slug;
  final String name;
  final List<String> services;

  factory OpenCity.fromJson(Map<String, dynamic> j) => OpenCity(
    slug: j['slug'] as String,
    name: j['name'] as String,
    services: ((j['services'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList(),
  );
}

class DocField {
  const DocField({
    required this.key,
    required this.label,
    required this.type,
    required this.required,
    this.hint,
  });
  final String key;
  final String label;

  /// text | date | year
  final String type;
  final bool required;
  final String? hint;

  factory DocField.fromJson(Map<String, dynamic> j) => DocField(
    key: j['key'] as String,
    label: j['label'] as String,
    type: j['type'] as String? ?? 'text',
    required: j['required'] != false,
    hint: j['hint'] as String?,
  );
}

/// One row of the checklist hub. Everything about it (sides, typed fields, camera hint) comes from the server.
class KycDoc {
  const KycDoc({
    required this.id,
    required this.label,
    required this.required,
    required this.sides,
    required this.camera,
    required this.hint,
    required this.fields,
    required this.state,
    required this.uploaded,
    this.rejectReason,
    this.status = '',
    this.meta = const {},
  });

  final String id;
  final String label;
  final bool required;

  /// 1 = single photo, 2 = front and back.
  final int sides;

  /// document | selfie | vehicle
  final String camera;
  final String hint;
  final List<DocField> fields;

  /// pending | uploaded | in_review | approved | action_needed
  final String state;
  final bool uploaded;

  /// Admin's reason (`rejectionReason`, falling back to the legacy `rejectReason`).
  final String? rejectReason;

  /// NOT_UPLOADED | PENDING | APPROVED | REJECTED (uppercase, from the server; derived from [state] when absent).
  final String status;
  final Map<String, String> meta;

  bool get needsAction => state == 'action_needed' || status == 'REJECTED';
  bool get isRejectedDoc => status == 'REJECTED';
  bool get isApprovedDoc => status == 'APPROVED';
  bool get isPendingDoc => status == 'PENDING';

  factory KycDoc.fromJson(Map<String, dynamic> j) => KycDoc(
    id: j['id'] as String,
    label: j['label'] as String,
    required: j['required'] != false,
    sides: (j['sides'] as num?)?.toInt() ?? 1,
    camera: j['camera'] as String? ?? 'document',
    hint: j['hint'] as String? ?? '',
    fields: ((j['fields'] as List?) ?? const [])
        .map((e) => DocField.fromJson(e as Map<String, dynamic>))
        .toList(),
    state: j['state'] as String? ?? 'pending',
    uploaded: j['uploaded'] == true,
    rejectReason: (j['rejectionReason'] ?? j['rejectReason']) as String?,
    status: _docStatus(j),
    meta: {
      for (final e in ((j['meta'] as Map?) ?? const {}).entries)
        e.key.toString(): e.value.toString(),
    },
  );
}

String _docStatus(Map<String, dynamic> j) {
  final raw = j['status'];
  if (raw is String && raw.isNotEmpty) return raw.toUpperCase();
  return switch (j['state']) {
    'approved' => 'APPROVED',
    'in_review' => 'PENDING',
    'action_needed' => 'REJECTED',
    _ => j['uploaded'] == true ? 'PENDING' : 'NOT_UPLOADED',
  };
}

class OnboardingProfile {
  const OnboardingProfile({
    this.language,
    this.citySlug,
    this.vehicleType,
    this.name,
    this.dob,
    this.gender,
    this.referralCode,
    this.complete = false,
    this.referredByCode,
    this.canApplyReferral,
  });
  final String? language;
  final String? citySlug;
  final String? vehicleType;
  final String? name;
  final String? dob;
  final String? gender;
  final String? referralCode;
  final bool complete;

  /// Server fields; both optional so an older server still parses (then [referralCode] / [complete] decide).
  final String? referredByCode;
  final bool? canApplyReferral;

  /// The code this pilot was referred with, if any.
  String? get appliedReferral {
    final c = (referredByCode ?? referralCode ?? '').trim();
    return c.isEmpty ? null : c;
  }

  /// Whether "Have a referral code?" may be offered at all.
  bool get referralOpen => canApplyReferral ?? (appliedReferral == null && !complete);

  factory OnboardingProfile.fromJson(Map<String, dynamic>? j) => j == null
      ? const OnboardingProfile()
      : OnboardingProfile(
          language: j['language'] as String?,
          citySlug: j['citySlug'] as String?,
          vehicleType: j['vehicleType'] as String?,
          name: j['name'] as String?,
          dob: j['dob'] as String?,
          gender: j['gender'] as String?,
          referralCode: j['referralCode'] as String?,
          complete: j['complete'] == true,
          referredByCode: j['referredByCode'] as String?,
          canApplyReferral: j['canApplyReferral'] as bool?,
        );
}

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
    this.documents = const [],
    this.profile = const OnboardingProfile(),
    this.canSubmit = false,
    this.payoutSet = false,
    this.shakthi = const ShakthiState(),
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
  final List<KycDoc> documents;
  final OnboardingProfile profile;
  final bool canSubmit;
  final bool payoutSet;
  final ShakthiState shakthi;

  bool get isApproved => status == 'approved';
  bool get isPending => status == 'pending';
  bool get isRejected => status == 'rejected';

  /// Rejected application (or any flagged document): the pilot must re-upload before going online.
  bool get needsReupload =>
      isRejected || (rejectedDocs.isNotEmpty && !isPending && !isApproved);

  factory KycStatus.fromJson(Map<String, dynamic> j) => KycStatus(
    status: (j['kycStatus'] ?? j['status']) as String? ?? 'not_started',
    rejectReason: j['rejectReason'] as String?,
    rejectedDocs: ((j['rejectedDocs'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList(),
    submittedAt: DateTime.tryParse(j['submittedAt']?.toString() ?? '')
        ?.toLocal(),
    name: j['name'] as String?,
    vehicleType: j['vehicleType'] as String?,
    vehicleNumber: j['vehicleNumber'] as String?,
    uploadedDocs: ((j['uploadedDocs'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList(),
    documents: ((j['documents'] as List?) ?? const [])
        .map((e) => KycDoc.fromJson(e as Map<String, dynamic>))
        .toList(),
    profile: OnboardingProfile.fromJson(j['profile'] as Map<String, dynamic>?),
    canSubmit: j['canSubmit'] == true,
    payoutSet: j['payoutSet'] == true,
    shakthi: ShakthiState.fromJson(j['shakthi'] as Map<String, dynamic>?),
  );
}

/// Prila Shakthi settings of a pilot. The card is shown only when [eligible] (verified woman pilot).
class ShakthiState {
  const ShakthiState({
    this.eligible = false,
    this.onlyMode = false,
    this.allowDaytimeParcels = false,
    this.safetyPaused = false,
  });

  final bool eligible;
  final bool onlyMode;
  final bool allowDaytimeParcels;
  final bool safetyPaused;

  factory ShakthiState.fromJson(Map<String, dynamic>? j) => ShakthiState(
    eligible: j?['eligible'] == true,
    onlyMode: j?['onlyMode'] == true,
    allowDaytimeParcels: j?['allowDaytimeParcels'] == true,
    safetyPaused: j?['safetyPaused'] == true,
  );
}

/// Safe payout summary from the server. The full account number never reaches the app after it is saved.
class PayoutSummary {
  const PayoutSummary({
    required this.set,
    this.method,
    this.holderName,
    this.accountLast4,
    this.ifsc,
    this.upiId,
  });
  final bool set;
  final String? method;
  final String? holderName;
  final String? accountLast4;
  final String? ifsc;
  final String? upiId;

  String get label => method == 'upi'
      ? (upiId ?? 'UPI')
      : '${ifsc ?? ''} ••••${accountLast4 ?? ''}'.trim();

  factory PayoutSummary.fromJson(Map<String, dynamic>? j) => PayoutSummary(
    set: j?['set'] == true,
    method: j?['method'] as String?,
    holderName: j?['holderName'] as String?,
    accountLast4: j?['accountLast4'] as String?,
    ifsc: j?['ifsc'] as String?,
    upiId: j?['upiId'] as String?,
  );
}

/// KYC lives on the server and is saved after every step. Locally we keep only the last known
/// status word, so the router can pick a screen without a network call.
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
  };

  /// Cached status for routing; refreshed by [fetchStatus].
  Future<String> cachedStatus() async =>
      (await _store.read(statusKey)) ?? 'not_started';

  /// Last confirmed status, or null when this phone has never confirmed one (cold start with no cache).
  /// Unknown is not the same as `not_started`: routing must wait for the server instead of guessing KYC.
  Future<String?> knownStatus() async {
    final s = await _store.read(statusKey);
    return (s == null || s.isEmpty) ? null : s;
  }

  Future<KycStatus> _read(Future<Response<Map<String, dynamic>>> call) async {
    try {
      final s = KycStatus.fromJson((await call).data ?? const {});
      await _store.write(statusKey, s.status);
      return s;
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<KycStatus> fetchStatus() =>
      _read(_dio.get<Map<String, dynamic>>('/pilot/kyc'));

  Future<List<OpenCity>> cities() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/pilot/onboarding/cities',
      );
      return ((res.data?['items'] as List?) ?? const [])
          .map((e) => OpenCity.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<KycStatus> saveProfile({
    required String language,
    required String citySlug,
    required String vehicleType,
    required String name,
    required String dob,
    required String gender,
    String? referralCode,
  }) => _read(
    _dio.put<Map<String, dynamic>>(
      '/pilot/onboarding/profile',
      data: {
        'language': language,
        'citySlug': citySlug,
        'vehicleType': vehicleType,
        'name': name,
        'dob': dob,
        'gender': gender,
        if (referralCode != null && referralCode.isNotEmpty)
          'referralCode': referralCode,
      },
    ),
  );

  /// Presign (folder "kyc" → server puts it under `kyc/<pilotId>/`), PUT the bytes, return the private storage key.
  Future<String> uploadPhoto(File file) async {
    final ext = file.path.split('.').last.toLowerCase();
    final contentType = allowedTypes[ext] ?? 'image/jpeg';
    try {
      final presign = await _dio.post<Map<String, dynamic>>(
        '/uploads/presign',
        data: {
          'folder': 'kyc',
          'contentType': contentType,
          'extension': allowedTypes.containsKey(ext) ? ext : 'jpg',
        },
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

  /// Saves one document on the server the moment it is ready (so nothing is lost if the app closes).
  Future<KycStatus> saveDocument(
    String docId, {
    required String key,
    String? backKey,
    Map<String, String>? meta,
  }) => _read(
    _dio.put<Map<String, dynamic>>(
      '/pilot/kyc/documents/$docId',
      data: {
        'key': key,
        'backKey': ?backKey,
        if (meta != null && meta.isNotEmpty) 'meta': meta,
      },
    ),
  );

  Future<KycStatus> submit() => _read(
    _dio.post<Map<String, dynamic>>(
      '/pilot/kyc/submit',
      data: {'acceptedRules': true},
    ),
  );

  Future<PayoutSummary> payout() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/pilot/payout');
      return PayoutSummary.fromJson(res.data);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<PayoutSummary> savePayout(Map<String, dynamic> body) async {
    try {
      final res = await _dio.put<Map<String, dynamic>>(
        '/pilot/payout',
        data: body,
      );
      return PayoutSummary.fromJson(res.data);
    } catch (e) {
      throw mapDioError(e);
    }
  }
}
