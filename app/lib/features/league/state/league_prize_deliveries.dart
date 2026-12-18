import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../group_standings/state/podium_deliveries.dart';
import '../data/league_repository.dart';
import 'league_providers.dart';

/// League prizes marked or undone on the device, `eventId/category` → delivered, as the medal
/// table's (docs/producto/premios.md, A).
final leaguePrizeDeliveriesProvider =
    NotifierProvider<LeaguePrizeDeliveries, Map<String, bool>>(
      LeaguePrizeDeliveries.new,
    );

class LeaguePrizeDeliveries extends DeliveryQueue {
  @override
  String get storeName => 'league-prize-deliveries';

  @override
  Future<void> sendOne(String eventId, String id, bool delivered) =>
      ref.read(leagueRepositoryProvider).deliverPrize(eventId, id, delivered);

  @override
  FutureProvider<Object?> listOf(String eventId) =>
      leaguePrizesProvider(eventId);
}
