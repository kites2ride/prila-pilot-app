/// One day on the earnings chart (IST calendar day, as the server buckets it).
class EarningsDay {
  const EarningsDay(this.day, this.paise);
  final DateTime day;
  final int paise;
}

DateTime? _ymd(Object? v) {
  final s = v?.toString();
  if (s == null || s.length < 10) return null;
  final y = int.tryParse(s.substring(0, 4));
  final m = int.tryParse(s.substring(5, 7));
  final d = int.tryParse(s.substring(8, 10));
  if (y == null || m == null || d == null) return null;
  return DateTime(y, m, d);
}

/// Turns `GET /pilot/earnings` into one entry per calendar day from `from` to `to`.
///
/// The server only sends days that had trips, so a quiet week would show one or two lonely bars.
/// Missing days become zero. If `from` / `to` are missing, the span of the returned days is used.
List<EarningsDay> earningsSeries(Map<String, dynamic> data) {
  final byDay = <DateTime, int>{};
  for (final raw in (data['chart'] as List?) ?? const []) {
    if (raw is! Map) continue;
    final d = _ymd(raw['day']);
    if (d == null) continue;
    byDay[d] = (byDay[d] ?? 0) + ((raw['amountPaise'] as num?)?.toInt() ?? 0);
  }
  var from = _ymd(data['from']);
  var to = _ymd(data['to']);
  if (byDay.isNotEmpty) {
    final sorted = byDay.keys.toList()..sort();
    from ??= sorted.first;
    to ??= sorted.last;
  }
  if (from == null || to == null || to.isBefore(from)) return const [];
  // A year-long span would be a server mistake; keep the chart readable.
  final days = to.difference(from).inDays + 1;
  if (days > 62) from = to.subtract(const Duration(days: 61));
  final out = <EarningsDay>[];
  for (var d = from; !d.isAfter(to); d = DateTime(d.year, d.month, d.day + 1)) {
    out.add(EarningsDay(d, byDay[d] ?? 0));
  }
  return out;
}
