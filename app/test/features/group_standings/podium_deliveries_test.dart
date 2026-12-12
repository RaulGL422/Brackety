import 'dart:async';

import 'package:brackety/features/group_standings/data/group_standings.dart';
import 'package:brackety/features/group_standings/data/podium.dart';
import 'package:brackety/features/group_standings/state/group_standings_providers.dart';
import 'package:brackety/features/group_standings/state/podium_deliveries.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/offline_fakes.dart';

/// «Premios entregados» must not flicker: the device's mark holds until the new list arrives.
void main() {
  test('a sent mark stays until the reloaded podiums arrive', () async {
    final loads = <Completer<List<Podium>>>[];
    final container = ProviderContainer(
      overrides: [
        ...quietQueueOverrides(),
        groupStandingsRepositoryProvider.overrideWithValue(_Repository()),
        podiumsProvider.overrideWith((ref, _) {
          loads.add(Completer());
          return loads.last.future;
        }),
      ],
    );
    addTearDown(container.dispose);
    container.listen(podiumsProvider('e1'), (_, _) {});
    final deliveries = container.read(podiumDeliveriesProvider.notifier);

    final sent = deliveries.mark('e1', 'g1', true);
    await pumpEventQueue();

    expect(
      loads,
      hasLength(2),
      reason: 'the list reloads once the server has it',
    );
    expect(container.read(podiumDeliveriesProvider), {'e1/g1': true});

    loads.last.complete(const []);
    expect(await sent, isTrue);
    expect(container.read(podiumDeliveriesProvider), isEmpty);
  });
}

class _Repository extends Fake implements GroupStandingsRepository {
  @override
  Future<void> deliver(String eventId, String groupId, bool delivered) async {}
}
