import 'package:flutter_test/flutter_test.dart';
import 'package:pilot/core/config/bootstrap_models.dart';
import 'package:pilot/features/kyc/data/kyc_repository.dart';
import 'package:pilot/features/rides/domain/trip_actions.dart';
import 'package:pilot/features/rides/domain/trip_view.dart';

void main() {
  const bike = {'serviceType': 'bike', 'paymentMethod': 'cash'};
  const parcelPickup = {'serviceType': 'parcel', 'payAt': 'pickup', 'paymentMethod': 'cash'};
  const parcelDrop = {'serviceType': 'parcel', 'payAt': 'drop', 'paymentMethod': 'cash'};

  group('Cancel ride', () {
    test('only before the trip starts', () {
      expect(cancelReasonsFor(TripStage.toPickup, bike), isNotEmpty);
      expect(cancelReasonsFor(TripStage.atPickup, bike), isNotEmpty);
      expect(cancelReasonsFor(TripStage.onTrip, bike), isEmpty);
      expect(cancelReasonsFor(TripStage.done, bike), isEmpty);
    });
    test('"Other" is always last; "Pickup too far" only on the way', () {
      expect(cancelReasonsFor(TripStage.toPickup, bike).last, CancelReason.other);
      expect(cancelReasonsFor(TripStage.toPickup, bike), contains(CancelReason.pickupTooFar));
      expect(cancelReasonsFor(TripStage.atPickup, bike), isNot(contains(CancelReason.pickupTooFar)));
    });
    test('"Sender refused to pay" only for parcels paid at pickup, at the pickup', () {
      expect(cancelReasonsFor(TripStage.atPickup, parcelPickup), contains(CancelReason.senderRefusedPayment));
      expect(cancelReasonsFor(TripStage.toPickup, parcelPickup), isNot(contains(CancelReason.senderRefusedPayment)));
      expect(cancelReasonsFor(TripStage.atPickup, parcelDrop), isNot(contains(CancelReason.senderRefusedPayment)));
      expect(cancelReasonsFor(TripStage.atPickup, bike), isNot(contains(CancelReason.senderRefusedPayment)));
    });
  });

  group('Money line', () {
    test('normal ride: collect cash at the end only', () {
      expect(paymentLineFor(TripStage.atPickup, bike), PaymentLine.none);
      expect(paymentLineFor(TripStage.onTrip, bike), PaymentLine.collectAtEnd);
    });
    test('parcel pay at pickup: collect before start, then "Paid at pickup"', () {
      expect(paymentLineFor(TripStage.toPickup, parcelPickup), PaymentLine.none);
      expect(paymentLineFor(TripStage.atPickup, parcelPickup), PaymentLine.collectFromSender);
      expect(paymentLineFor(TripStage.onTrip, parcelPickup), PaymentLine.paidAtPickup);
    });
    test('parcel pay at drop: collect from the receiver', () {
      expect(paymentLineFor(TripStage.atPickup, parcelDrop), PaymentLine.none);
      expect(paymentLineFor(TripStage.onTrip, parcelDrop), PaymentLine.collectFromReceiver);
    });
    test('online payment: nothing to collect', () {
      expect(paymentLineFor(TripStage.onTrip, {'serviceType': 'bike', 'paymentMethod': 'upi'}), PaymentLine.none);
    });
  });

  test('Call sender: parcels only, while the delivery is active', () {
    expect(canCallSender(TripStage.toPickup, parcelDrop), isTrue);
    expect(canCallSender(TripStage.onTrip, parcelPickup), isTrue);
    expect(canCallSender(TripStage.done, parcelDrop), isFalse);
    expect(canCallSender(TripStage.onTrip, bike), isFalse);
  });

  group('KYC', () {
    test('status from the server, rejection reason and docs', () {
      final s = KycStatus.fromJson({
        'status': 'rejected',
        'rejectReason': 'RC photo is blurred',
        'rejectedDocs': ['rc'],
        'submittedAt': '2026-11-16T10:00:00.000Z',
        'vehicleNumber': 'TS03AB1234',
      });
      expect(s.isRejected, isTrue);
      expect(s.rejectReason, 'RC photo is blurred');
      expect(s.rejectedDocs, ['rc']);
      expect(s.submittedAt, isNotNull);
    });
    test('document list is server-driven, with a safe fallback', () {
      final c = BootstrapConfig.fromJson({
        'kycDocuments': {
          'bike': [
            {'id': 'dl', 'label': 'Driving Licence', 'required': true},
            {'id': 'pollution', 'label': 'Pollution certificate', 'required': false},
          ],
        },
        'support': {'phone': ' '},
      });
      expect(c.kycDocsFor('bike').map((d) => d.id), ['dl', 'pollution']);
      expect(c.kycDocsFor('bike').last.required, isFalse);
      expect(c.kycDocsFor('auto').map((d) => d.id), ['dl', 'rc', 'id', 'selfie', 'bank']);
      expect(c.supportPhone, isNull, reason: 'blank phone → hide "Contact admin"');
    });
  });
}
