import 'package:flutter/services.dart';

/// Referral codes are A-Z / 0-9 only, upper case, at most [referralCodeMaxLength] characters.
const referralCodeMaxLength = 12;

/// Upper-cases, drops anything that is not A-Z / 0-9 (spaces included) and caps the length.
String normalizeReferralCode(String raw) {
  final clean = raw.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
  return clean.length > referralCodeMaxLength ? clean.substring(0, referralCodeMaxLength) : clean;
}

/// Live input formatter for the referral field: typing "prl 7k92" shows `PRL7K92`.
class ReferralCodeFormatter extends TextInputFormatter {
  const ReferralCodeFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = normalizeReferralCode(newValue.text);
    final base = newValue.selection.baseOffset;
    final offset = base < 0 ? text.length : normalizeReferralCode(newValue.text.substring(0, base.clamp(0, newValue.text.length))).length;
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: offset.clamp(0, text.length)));
  }
}

enum ReferralStatus {
  pending,
  qualified,
  credited,
  rejected;

  static ReferralStatus parse(Object? raw) => switch (raw?.toString().toUpperCase()) {
    'QUALIFIED' => ReferralStatus.qualified,
    'CREDITED' => ReferralStatus.credited,
    'REJECTED' => ReferralStatus.rejected,
    _ => ReferralStatus.pending,
  };
}

class ReferralStats {
  const ReferralStats({this.totalInvited = 0, this.pendingCount = 0, this.qualifiedCount = 0, this.totalEarnedPaise = 0});

  final int totalInvited;
  final int pendingCount;
  final int qualifiedCount;
  final int totalEarnedPaise;

  factory ReferralStats.fromJson(Map<String, dynamic>? j) => ReferralStats(
    totalInvited: (j?['totalInvited'] as num?)?.toInt() ?? 0,
    pendingCount: (j?['pendingCount'] as num?)?.toInt() ?? 0,
    qualifiedCount: (j?['qualifiedCount'] as num?)?.toInt() ?? 0,
    totalEarnedPaise: (j?['totalEarnedPaise'] as num?)?.toInt() ?? 0,
  );
}

class ReferralEntry {
  const ReferralEntry({this.name, required this.status, required this.completedTrips, required this.requiredTrips, this.createdAt});

  /// First name only; null when the invited pilot has not given one yet.
  final String? name;
  final ReferralStatus status;
  final int completedTrips;
  final int requiredTrips;
  final DateTime? createdAt;

  factory ReferralEntry.fromJson(Map<String, dynamic> j) => ReferralEntry(
    name: (j['name'] as String?)?.trim().isEmpty ?? true ? null : (j['name'] as String).trim(),
    status: ReferralStatus.parse(j['status']),
    completedTrips: (j['completedTripsCount'] as num?)?.toInt() ?? 0,
    requiredTrips: (j['requiredTrips'] as num?)?.toInt() ?? 0,
    createdAt: DateTime.tryParse(j['createdAt']?.toString() ?? '')?.toLocal(),
  );
}

/// GET /pilot/referrals/me. [referralCode] is null until the pilot taps Generate.
class PilotReferralView {
  const PilotReferralView({
    this.referralCode,
    this.shareUrl,
    this.shareMessageEn,
    this.shareMessageTe,
    this.requiredTrips = 0,
    this.rewardPaise = 0,
    this.stats = const ReferralStats(),
    this.referrals = const [],
    this.referredByCode,
    this.canApplyReferral,
  });

  final String? referralCode;

  /// The code this pilot signed up with (read-only), or null.
  final String? referredByCode;
  final bool? canApplyReferral;
  final String? shareUrl;
  final String? shareMessageEn;
  final String? shareMessageTe;
  final int requiredTrips;
  final int rewardPaise;
  final ReferralStats stats;
  final List<ReferralEntry> referrals;

  bool get hasCode => (referralCode ?? '').isNotEmpty;

  /// The server-written share text for [languageCode] (Telugu or English), falling back to the other
  /// language and finally to the bare code. Both texts already contain the code and the download link.
  String shareMessage(String languageCode) {
    String? clean(String? s) => (s == null || s.trim().isEmpty) ? null : s;
    final en = clean(shareMessageEn);
    final te = clean(shareMessageTe);
    final pick = languageCode == 'te' ? (te ?? en) : (en ?? te);
    return pick ?? [referralCode, shareUrl].whereType<String>().join(' ');
  }

  factory PilotReferralView.fromJson(Map<String, dynamic> j) => PilotReferralView(
    referralCode: (j['referralCode'] as String?)?.trim().isEmpty ?? true ? null : (j['referralCode'] as String).trim(),
    referredByCode: (j['referredByCode'] is String && (j['referredByCode'] as String).trim().isNotEmpty) ? (j['referredByCode'] as String).trim().toUpperCase() : null,
    canApplyReferral: j['canApplyReferral'] as bool?,
    shareUrl: j['shareUrl'] as String?,
    shareMessageEn: j['shareMessageEn'] as String?,
    shareMessageTe: j['shareMessageTe'] as String?,
    requiredTrips: (j['requiredTrips'] as num?)?.toInt() ?? 0,
    rewardPaise: (j['rewardPaise'] as num?)?.toInt() ?? 0,
    stats: ReferralStats.fromJson(j['stats'] as Map<String, dynamic>?),
    referrals: ((j['referrals'] as List?) ?? const []).map((e) => ReferralEntry.fromJson(e as Map<String, dynamic>)).toList(),
  );
}
