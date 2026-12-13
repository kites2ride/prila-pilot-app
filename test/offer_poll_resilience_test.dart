import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilot/features/rides/application/pilot_ride_session.dart';
import 'package:pilot/features/rides/data/ride_repository.dart';

class _FakeRepo implements PilotRideRepository {
  Map<String, dynamic>? activeRide;
  List<Map<String, dynamic>> offersList = [];
  var failing = false;

  @override
  Future<Map<String, dynamic>?> active() async {
    if (failing) throw Exception('offline');
    return activeRide;
  }

  @override
  Future<List<Map<String, dynamic>>> offers() async {
    if (failing) throw Exception('offline');
    return offersList;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('a failed poll keeps the offer / ride; only a confirmed empty 200 clears it', () async {
    final repo = _FakeRepo()
      ..offersList = [
        {'id': 'r1', 'status': 'searching'},
      ];
    final c = ProviderContainer(overrides: [pilotRideRepositoryProvider.overrideWithValue(repo)]);
    addTearDown(c.dispose);
    final ctl = c.read(pilotOfferProvider.notifier);

    await ctl.refresh();
    expect(c.read(pilotOfferProvider).valueOrNull?['id'], 'r1');
    expect(ctl.confirmedEmpty, isFalse);

    // 4G blip: nothing is cleared (so the alert sound keeps ringing, the trip screen stays).
    repo.failing = true;
    await ctl.refresh();
    expect(c.read(pilotOfferProvider).valueOrNull?['id'], 'r1');
    expect(ctl.confirmedEmpty, isFalse);

    // Back online and the server says there is nothing: now it is really gone.
    repo.failing = false;
    repo.offersList = [];
    await ctl.refresh();
    expect(c.read(pilotOfferProvider).valueOrNull, isNull);
    expect(ctl.confirmedEmpty, isTrue);
  });

  test('an active ride that disappears is only "confirmed empty" after a good reply', () async {
    final repo = _FakeRepo()..activeRide = {'id': 'r1', 'status': 'pilot_assigned'};
    final c = ProviderContainer(overrides: [pilotRideRepositoryProvider.overrideWithValue(repo)]);
    addTearDown(c.dispose);
    final ctl = c.read(pilotOfferProvider.notifier);

    await ctl.refresh();
    repo.failing = true;
    await ctl.refresh();
    expect(c.read(pilotOfferProvider).valueOrNull?['status'], 'pilot_assigned');

    repo.failing = false;
    repo.activeRide = null; // rider cancelled
    await ctl.refresh();
    expect(c.read(pilotOfferProvider).valueOrNull, isNull);
    expect(ctl.confirmedEmpty, isTrue);
  });
}
