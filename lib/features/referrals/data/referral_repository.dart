import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pilot/core/network/api_client.dart';
import 'package:pilot/features/referrals/domain/referral_view.dart';

final referralRepositoryProvider = Provider<ReferralRepository>((ref) => ReferralRepository(ref.watch(dioProvider)));

/// Referral dashboard. Auto-disposed so opening Refer & Earn always reads fresh numbers.
final pilotReferralProvider = FutureProvider.autoDispose<PilotReferralView>((ref) => ref.watch(referralRepositoryProvider).fetchMe());

class ReferralRepository {
  ReferralRepository(this._dio);
  final Dio _dio;

  Future<PilotReferralView> fetchMe() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/pilot/referrals/me');
      return PilotReferralView.fromJson(res.data ?? const {});
    } catch (e) {
      throw mapDioError(e);
    }
  }

  /// Idempotent: calling it again returns the same code. Callers refresh [fetchMe] afterwards.
  Future<void> generate() async {
    try {
      await _dio.post<Map<String, dynamic>>('/pilot/referrals/generate');
    } catch (e) {
      throw mapDioError(e);
    }
  }
}
