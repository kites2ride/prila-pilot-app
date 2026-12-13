import 'package:pilot/features/rides/domain/trip_view.dart';

/// Server reason codes for POST /pilot/rides/:id/cancel.
abstract final class CancelReason {
  static const vehicleProblem = 'vehicle_problem';
  static const pickupTooFar = 'pickup_too_far';
  static const riderNotReachable = 'rider_not_reachable';
  static const personalEmergency = 'personal_emergency';
  static const senderRefusedPayment = 'sender_refused_payment';
  /// Prila Shakthi ride only: a man boarded. Penalty-free.
  static const malePassengerOnShakthi = 'MALE_PASSENGER_ON_SHAKTHI';
  static const other = 'other';
}

bool isShakthi(Map<String, dynamic>? ride) => ride?['shakthiRequested'] == true;

bool isParcel(Map<String, dynamic>? ride) => ride?['serviceType'] == 'parcel';

/// Parcel paid by the sender at pickup (cash).
bool paysAtPickup(Map<String, dynamic>? ride) =>
    isParcel(ride) && ride?['payAt'] == 'pickup' && (ride?['paymentMethod'] ?? 'cash') == 'cash';

/// Parcel paid by the receiver at drop (cash).
bool paysAtDrop(Map<String, dynamic>? ride) =>
    isParcel(ride) && ride?['payAt'] == 'drop' && (ride?['paymentMethod'] ?? 'cash') == 'cash';

/// The pilot may cancel only before the trip starts. Empty list = no Cancel button.
List<String> cancelReasonsFor(TripStage stage, Map<String, dynamic>? ride) {
  if (stage != TripStage.toPickup && stage != TripStage.atPickup) return const [];
  return [
    CancelReason.vehicleProblem,
    if (stage == TripStage.toPickup) CancelReason.pickupTooFar,
    CancelReason.riderNotReachable,
    CancelReason.personalEmergency,
    if (isShakthi(ride)) CancelReason.malePassengerOnShakthi,
    // Sender refusing the fare can only happen face to face, at pickup.
    if (stage == TripStage.atPickup && paysAtPickup(ride)) CancelReason.senderRefusedPayment,
    CancelReason.other,
  ];
}

/// What the money line on the trip panel says.
enum PaymentLine {
  /// Normal ride: collect cash at the end.
  collectAtEnd,

  /// Parcel, pay at pickup, before starting: collect from the sender (start needs a tick).
  collectFromSender,

  /// Parcel, pay at pickup, on the way: nothing to collect.
  paidAtPickup,

  /// Parcel, pay at drop, on the way: collect from the receiver (or "Receiver didn't pay").
  collectFromReceiver,

  /// Nothing to show (online payment, or a stage where money doesn't come up).
  none,
}

PaymentLine paymentLineFor(TripStage stage, Map<String, dynamic>? ride) {
  final cash = (ride?['paymentMethod'] ?? 'cash') == 'cash';
  if (!cash) return PaymentLine.none;
  if (paysAtPickup(ride)) {
    return switch (stage) {
      TripStage.atPickup => PaymentLine.collectFromSender,
      TripStage.onTrip => PaymentLine.paidAtPickup,
      _ => PaymentLine.none,
    };
  }
  if (stage != TripStage.onTrip) return PaymentLine.none;
  return paysAtDrop(ride) ? PaymentLine.collectFromReceiver : PaymentLine.collectAtEnd;
}

/// "Call sender" for parcels, while the delivery is active.
bool canCallSender(TripStage stage, Map<String, dynamic>? ride) =>
    isParcel(ride) && (stage == TripStage.toPickup || stage == TripStage.atPickup || stage == TripStage.onTrip);
