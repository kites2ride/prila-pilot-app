import 'package:intl/intl.dart';
import 'package:pilot/features/rides/domain/trip_view.dart' show cleanAddress;

/// Everything the Ride Details screen shows, read once from `GET /pilot/rides/:id`.
/// Pure data: no widgets, so it is unit-tested with plain maps.
class RideDetailsView {
  const RideDetailsView({
    required this.id,
    required this.serviceType,
    required this.completed,
    required this.cancelled,
    required this.at,
    required this.earningPaise,
    required this.commissionPaise,
    required this.farePaise,
    required this.waitingPaise,
    required this.surgePaise,
    required this.boostPaise,
    required this.distanceKm,
    required this.durationMin,
    required this.pickup,
    required this.drop,
    required this.baseFarePaise,
    required this.ratePerKmPaise,
    required this.ratePerMinPaise,
    required this.minimumFarePaise,
    required this.commissionPercent,
  });

  final String id;
  final String serviceType;
  final bool completed;
  final bool cancelled;
  final DateTime? at;

  /// What the pilot keeps (cancelled trips: the cancellation fee, usually 0).
  final int earningPaise;
  final int commissionPaise;

  /// Customer fare without the waiting / surge / boost lines below, so the rows add up to the total.
  final int farePaise;
  final int waitingPaise;
  final int surgePaise;
  final int boostPaise;
  final double distanceKm;
  final double durationMin;
  final String pickup;
  final String drop;

  // Rate card: the fare snapshot this trip was priced with (city + vehicle at booking time).
  final int baseFarePaise;
  final int ratePerKmPaise;
  final int ratePerMinPaise;
  final int minimumFarePaise;
  final int commissionPercent;

  /// `PRL` + last 8 hex of the id, e.g. `#PRL1A2B3C4D`. Prefix normal, [idSuffix] bold.
  static const idPrefix = '#PRL';
  String get idSuffix => id.length <= 8 ? id.toUpperCase() : id.substring(id.length - 8).toUpperCase();
  String get displayId => '$idPrefix$idSuffix';

  /// Net earning per km driven (paise), or null when the distance is unknown.
  int? get earnedPerKmPaise => distanceKm > 0 ? (earningPaise / distanceKm).round() : null;

  int get grossPaise => earningPaise + commissionPaise;
  bool get hasBonus => surgePaise > 0 || boostPaise > 0;

  factory RideDetailsView.fromJson(Map<dynamic, dynamic> r) {
    int i(Object? v) => (v as num?)?.round() ?? 0;
    final status = r['status']?.toString() ?? '';
    final cancelled = status == 'cancelled';
    final fare = r['fare'] is Map ? r['fare'] as Map : const {};

    final distM = (r['actualDistanceM'] ?? r['distanceM']) as num?;
    final durS = (r['actualDurationSec'] ?? r['durationSec']) as num?;
    final quotedKm = ((r['distanceM'] as num?) ?? 0) / 1000;
    final quotedMin = ((r['durationSec'] as num?) ?? 0) / 60;

    final commission = cancelled ? 0 : i(r['commissionPaise']);
    final earning = cancelled ? i(r['cancellationFeePaise']) : i(r['pilotNetPaise']);

    // Extras are reported separately; the customer-fare row is the remainder so everything ties out.
    final waiting = cancelled ? 0 : i(fare['waitingPaise']);
    final boost = cancelled ? 0 : i(r['boostPaise']);
    final normal = i(fare['normalFarePaise']);
    final surgeMul = (fare['surgeMultiplier'] as num?)?.toDouble() ?? 1;
    final preBoostTotal = i(fare['totalPaise']) - i(fare['boostPaise']);
    final surge = (!cancelled && surgeMul > 1 && normal > 0 && preBoostTotal > normal) ? preBoostTotal - normal : 0;
    final gross = earning + commission;
    final plain = (gross - waiting - boost - surge).clamp(0, 1 << 40);

    final base = i(fare['baseFarePaise']);
    final perKm = quotedKm > 0 ? (i(fare['distancePaise']) / quotedKm).round() : 0;
    final perMin = quotedMin > 0 ? (i(fare['timePaise']) / quotedMin).round() : 0;
    final pct = !cancelled && gross > 0 && commission > 0 ? (commission * 100 / gross).round() : 0;

    DateTime? at;
    for (final k in const ['completedAt', 'updatedAt', 'createdAt']) {
      at = DateTime.tryParse(r[k]?.toString() ?? '')?.toLocal();
      if (at != null) break;
    }

    return RideDetailsView(
      id: r['id']?.toString() ?? '',
      serviceType: r['serviceType']?.toString() ?? '',
      completed: status == 'completed' || status == 'paid',
      cancelled: cancelled,
      at: at,
      earningPaise: earning,
      commissionPaise: commission,
      farePaise: plain,
      waitingPaise: waiting,
      surgePaise: surge,
      boostPaise: boost,
      distanceKm: (distM ?? 0) / 1000,
      durationMin: (durS ?? 0) / 60,
      pickup: _place(r['pickup']),
      drop: _place(r['drop']),
      baseFarePaise: base,
      ratePerKmPaise: perKm,
      ratePerMinPaise: perMin,
      minimumFarePaise: i(fare['minimumFarePaise']),
      commissionPercent: pct,
    );
  }
}

String _place(Object? p) {
  if (p is! Map) return '';
  final name = p['name']?.toString().trim() ?? '';
  final addr = cleanAddress(p['address']?.toString());
  if (name.isEmpty) return addr;
  if (addr.isEmpty || addr.toLowerCase().startsWith(name.toLowerCase())) return addr.isEmpty ? name : addr;
  return '$name, $addr';
}

/// `₹106`, or `₹14.02` when there are paise worth showing.
String inrText(int paise) {
  final v = paise / 100;
  return '₹${paise % 100 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(2)}';
}

/// `6:17 pm | 15 December, 2026`
String rideStamp(DateTime at, String locale) {
  final time = DateFormat('h:mm a', locale).format(at).toLowerCase();
  return '$time | ${DateFormat('d MMMM, y', locale).format(at)}';
}
