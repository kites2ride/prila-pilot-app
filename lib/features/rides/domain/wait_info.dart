/// Pickup waiting facts read from the server's ride payload. Every field is optional on the wire,
/// so each one has a safe default; the server stays the authority for what is actually billed.
class WaitInfo {
  const WaitInfo({this.arrivedAt, this.freeSeconds = defaultFreeSeconds, this.perMinutePaise = defaultPerMinutePaise});

  static const defaultFreeSeconds = 180;
  static const defaultPerMinutePaise = 100;

  /// When the pilot marked Arrived (local time); null when the payload has no usable stamp.
  final DateTime? arrivedAt;
  final int freeSeconds;
  final int perMinutePaise;

  factory WaitInfo.fromRide(Map<String, dynamic> ride) {
    int positive(Object? v, int fallback) {
      final n = v is num ? v : num.tryParse('${v ?? ''}');
      return n == null || n < 0 ? fallback : n.toInt();
    }

    return WaitInfo(
      arrivedAt: _arrivedAt(ride),
      freeSeconds: positive(ride['freeWaitSeconds'], defaultFreeSeconds),
      perMinutePaise: positive(ride['waitingPerMinutePaise'], defaultPerMinutePaise),
    );
  }

  /// Top-level `arrivedAt`, then the `pilot_arrived` timeline entry.
  static DateTime? _arrivedAt(Map<String, dynamic> ride) {
    final direct = DateTime.tryParse(ride['arrivedAt']?.toString() ?? '');
    if (direct != null) return direct.toLocal();
    final tl = ride['timeline'];
    if (tl is List) {
      for (final e in tl.reversed) {
        if (e is Map && e['to'] == 'pilot_arrived') {
          final at = DateTime.tryParse(e['at']?.toString() ?? '');
          if (at != null) return at.toLocal();
        }
      }
    }
    return null;
  }
}

/// `fare.waitingPaise` (0 when absent / not yet charged).
int waitingChargePaise(Map<String, dynamic> ride) {
  final fare = ride['fare'];
  final v = fare is Map ? fare['waitingPaise'] : null;
  final n = v is num ? v : num.tryParse('${v ?? ''}');
  return n == null || n < 0 ? 0 : n.toInt();
}
