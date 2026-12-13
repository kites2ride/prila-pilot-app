import 'package:intl/intl.dart';
import 'package:pilot/features/account/domain/pilot_profile_view.dart';
import 'package:pilot/features/rides/domain/trip_view.dart' show cleanAddress;
import 'package:pilot/l10n/app_localizations.dart';

/// Display helpers for rider reviews. The server stores stable English keys (`on_time`, `bike`…);
/// the screen must never show them raw.

const _positiveTags = {
  'polite',
  'safe',
  'on_time',
  'clean_vehicle',
  'knew_route',
};
const _negativeTags = {
  'rude',
  'unsafe_driving',
  'asked_extra_money',
  'late',
  'dirty_vehicle',
  'wrong_route',
};

/// Localised chip text. Unknown keys fall back to "Title case with spaces" so new server tags still read well.
String reviewTagLabel(AppLocalizations l10n, String tag) =>
    switch (tag.trim().toLowerCase()) {
      'polite' => l10n.reviewTagPolite,
      'safe' => l10n.reviewTagSafe,
      'on_time' => l10n.reviewTagOnTime,
      'clean_vehicle' => l10n.reviewTagClean,
      'knew_route' => l10n.reviewTagKnewRoute,
      'rude' => l10n.reviewTagRude,
      'unsafe_driving' => l10n.reviewTagUnsafe,
      'asked_extra_money' => l10n.reviewTagExtraMoney,
      'late' => l10n.reviewTagLate,
      'dirty_vehicle' => l10n.reviewTagDirty,
      'wrong_route' => l10n.reviewTagWrongRoute,
      _ => humanizeKey(tag),
    };

enum ReviewTagTone { positive, negative, neutral }

ReviewTagTone reviewTagTone(String tag) {
  final t = tag.trim().toLowerCase();
  if (_positiveTags.contains(t)) return ReviewTagTone.positive;
  if (_negativeTags.contains(t)) return ReviewTagTone.negative;
  return ReviewTagTone.neutral;
}

/// `bike` → `Bike`. Empty when the server sent nothing.
String reviewServiceLabel(AppLocalizations l10n, Object? service) {
  final s = service?.toString().trim() ?? '';
  return s.isEmpty ? '' : vehicleTypeLabel(l10n, s.toLowerCase());
}

/// Trip time from the review's `at` field (ISO string), or null when missing / unparsable.
String? reviewWhen(Object? at, {String? locale}) {
  final d = DateTime.tryParse(at?.toString() ?? '')?.toLocal();
  return d == null ? null : DateFormat('d MMM, h:mm a', locale).format(d);
}

final _pincode = RegExp(r'[,\s]*\b[1-9]\d{5}\b');
final _country = RegExp(r',?\s*India\s*$', caseSensitive: false);

/// Place text for reading: Plus Code prefix, trailing pincode and ", India" removed.
String reviewPlace(Object? place) {
  var s = cleanAddress(place?.toString());
  s = s.replaceAll(_pincode, '').replaceFirst(_country, '').trim();
  return s.replaceFirst(RegExp(r'[,\s]+$'), '');
}

/// `Pickup → Drop`, or just the half we have, or '' when neither is known.
String reviewRoute(Object? pickup, Object? drop) {
  final a = reviewPlace(pickup);
  final b = reviewPlace(drop);
  if (a.isNotEmpty && b.isNotEmpty) return '$a → $b';
  return a.isNotEmpty ? a : b;
}
