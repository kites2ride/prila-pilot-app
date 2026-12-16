import 'package:pilot/features/account/domain/pilot_profile_view.dart';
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

/// Star distribution `{5: n, 4: n, …, 1: n}` from the server's `breakdown`; falls back to counting
/// the loaded `items` for older servers. Always has all five keys.
Map<int, int> reviewBreakdown(Object? breakdown, List items) {
  final out = {for (var i = 5; i >= 1; i--) i: 0};
  if (breakdown is Map) {
    for (final e in breakdown.entries) {
      final star = int.tryParse(e.key.toString());
      final n = (e.value as num?)?.toInt();
      if (star != null && n != null && out.containsKey(star)) out[star] = n < 0 ? 0 : n;
    }
    return out;
  }
  for (final raw in items) {
    if (raw is! Map) continue;
    final star = (raw['rating'] as num?)?.toInt();
    if (star != null && out.containsKey(star)) out[star] = out[star]! + 1;
  }
  return out;
}

/// Positive tag → count, biggest first (ties by key). Negative tags are never tallied as compliments.
List<MapEntry<String, int>> reviewCompliments(Object? compliments, List items) {
  final counts = <String, int>{};
  if (compliments is Map) {
    for (final e in compliments.entries) {
      final k = e.key.toString().trim().toLowerCase();
      final n = (e.value as num?)?.toInt() ?? 0;
      if (n > 0 && reviewTagTone(k) == ReviewTagTone.positive) counts[k] = n;
    }
  } else {
    for (final raw in items) {
      if (raw is! Map) continue;
      for (final t in (raw['tags'] as List?) ?? const []) {
        final k = t.toString().trim().toLowerCase();
        if (reviewTagTone(k) == ReviewTagTone.positive) counts[k] = (counts[k] ?? 0) + 1;
      }
    }
  }
  return counts.entries.toList()
    ..sort((a, b) {
      final c = b.value.compareTo(a.value);
      return c != 0 ? c : a.key.compareTo(b.key);
    });
}
