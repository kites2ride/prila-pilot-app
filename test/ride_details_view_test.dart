import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pilot/features/rides/domain/ride_details_view.dart';

Map<String, dynamic> _ride({String status = 'completed'}) => {
  'id': '65a1b2c3d4e5f60718293a4b',
  'status': status,
  'serviceType': 'bike',
  'distanceM': 7000,
  'durationSec': 1500,
  'actualDistanceM': 7560,
  'actualDurationSec': 1582,
  'pilotNetPaise': 10600,
  'commissionPaise': 0,
  'cancellationFeePaise': 2000,
  'boostPaise': 0,
  'completedAt': '2026-12-15T12:47:00.000Z',
  'pickup': {'name': 'Hitech City Metro Station', 'address': 'Hitech City Metro Station, Madhapur 500081, India'},
  'drop': {'name': 'Charminar', 'address': 'Charminar, Ghansi Bazaar'},
  'fare': <String, dynamic>{
    'baseFarePaise': 2500,
    'distancePaise': 7000,
    'timePaise': 1000,
    'waitingPaise': 0,
    'normalFarePaise': 10600,
    'surgeMultiplier': 1,
    'totalPaise': 10600,
    'minimumFarePaise': 3000,
  },
};

void main() {
  test('completed trip: id, distance, per-km and zero commission', () {
    final v = RideDetailsView.fromJson(_ride());
    expect(v.displayId, '#PRL18293A4B');
    expect(v.idSuffix, '18293A4B');
    expect(v.completed, isTrue);
    expect(v.distanceKm, closeTo(7.56, 0.001));
    expect(v.earningPaise, 10600);
    expect(v.commissionPaise, 0);
    expect(v.earnedPerKmPaise, 1402); // ₹14.02 per km
    expect(inrText(v.earnedPerKmPaise!), '₹14.02');
    expect(inrText(10600), '₹106');
    expect(v.pickup, startsWith('Hitech City Metro Station'));
  });

  test('rows add up: fare + waiting + surge + boost = earning + commission', () {
    final r = _ride()
      ..['pilotNetPaise'] = 9000
      ..['commissionPaise'] = 2000
      ..['boostPaise'] = 500;
    (r['fare'] as Map)
      ..['waitingPaise'] = 300
      ..['surgeMultiplier'] = 1.2
      ..['normalFarePaise'] = 9000
      ..['boostPaise'] = 500
      ..['totalPaise'] = 10500; // includes the 500 boost
    final v = RideDetailsView.fromJson(r);
    expect(v.surgePaise, 1000); // (10500 - 500 boost) - 9000 normal
    expect(v.farePaise + v.waitingPaise + v.surgePaise + v.boostPaise, v.earningPaise + v.commissionPaise);
    expect(v.commissionPercent, 18);
    expect(v.hasBonus, isTrue);
  });

  test('cancelled trip shows only the cancellation fee, no commission', () {
    final v = RideDetailsView.fromJson(_ride(status: 'cancelled'));
    expect(v.cancelled, isTrue);
    expect(v.earningPaise, 2000);
    expect(v.commissionPaise, 0);
    expect(v.surgePaise + v.waitingPaise + v.boostPaise, 0);
  });

  test('rate card values come from the trip fare snapshot', () {
    final v = RideDetailsView.fromJson(_ride());
    expect(v.baseFarePaise, 2500);
    expect(v.ratePerKmPaise, 1000);
    expect(v.minimumFarePaise, 3000);
  });

  test('timestamp format', () async {
    await initializeDateFormatting('en');
    expect(rideStamp(DateTime(2026, 12, 15, 18, 17), 'en'), '6:17 pm | 15 December, 2026');
  });
}
