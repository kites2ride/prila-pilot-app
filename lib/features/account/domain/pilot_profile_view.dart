import 'package:pilot/l10n/app_localizations.dart';

/// Display-only helpers for the pilot's own details (home greeting, readiness card, account header).
/// Nothing here changes what is sent to or stored on the server.

/// First word of the profile name, or null when the name is empty (the UI then says "Hello, Pilot").
String? pilotFirstName(String? name) {
  final parts = (name ?? '').trim().split(RegExp(r'\s+'));
  return parts.first.isEmpty ? null : parts.first;
}

/// Up to two initials ("Sai Krishna Reddy" → "SK"). Empty when there is no name.
String pilotInitials(String? name) {
  final parts = (name ?? '')
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '';
  String first(String s) => String.fromCharCode(s.runes.first).toUpperCase();
  return parts.length == 1
      ? first(parts.first)
      : first(parts.first) + first(parts[1]);
}

/// `+919876543210` / `9876543210` → `+91 98765 43210`. Anything else is shown as stored.
String formatPilotPhone(String? raw) {
  final p = (raw ?? '').replaceAll(RegExp(r'[\s-]'), '');
  final m = RegExp(r'^(?:\+?91)?(\d{5})(\d{5})$').firstMatch(p);
  return m == null ? p : '+91 ${m.group(1)} ${m.group(2)}';
}

/// Localised vehicle name. Unknown server values are capitalised instead of shown raw.
String vehicleTypeLabel(AppLocalizations l10n, String? type) => switch (type) {
  'bike' => l10n.vehicleBike,
  'auto' => l10n.vehicleAuto,
  'parcel' => l10n.vehicleParcel,
  'logistics' => l10n.vehicleLogistics,
  _ => humanizeKey(type ?? ''),
};

/// `Bike · AP39AL3466`; either half may be missing.
String vehicleLine(AppLocalizations l10n, String? type, String? plate) {
  final t = (type ?? '').isEmpty ? '' : vehicleTypeLabel(l10n, type);
  final p = (plate ?? '').trim().toUpperCase();
  return [t, p].where((e) => e.isNotEmpty).join(' · ');
}

/// `on_time` → `On time`, `UNSAFE-driving` → `Unsafe driving`. Used as the fallback for unknown server keys.
String humanizeKey(String key) {
  final words = key
      .trim()
      .replaceAll(RegExp(r'[_\-\s]+'), ' ')
      .trim()
      .toLowerCase();
  if (words.isEmpty) return '';
  return words[0].toUpperCase() + words.substring(1);
}

/// What the KYC pill says. Only [incomplete] sends the pilot to the KYC screens.
enum KycBadge {
  approved,
  inReview,
  rejected,
  incomplete;

  static KycBadge of(String? status) => switch (status) {
    'approved' => KycBadge.approved,
    'pending' => KycBadge.inReview,
    'rejected' => KycBadge.rejected,
    _ => KycBadge.incomplete,
  };

  String label(AppLocalizations l10n) => switch (this) {
    KycBadge.approved => l10n.kycApprovedBadge,
    KycBadge.inReview => l10n.kycInReviewBadge,
    KycBadge.rejected => l10n.kycRejectedBadge,
    KycBadge.incomplete => l10n.kycTitle,
  };

  /// Routes that exist and do not bounce an approved pilot back to /home. Approved → none.
  String? get route => switch (this) {
    KycBadge.approved => null,
    KycBadge.inReview || KycBadge.rejected => '/kyc-review',
    KycBadge.incomplete => '/kyc',
  };
}
