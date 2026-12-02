import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/group_standings.dart';

final groupStandingsProvider = FutureProvider.autoDispose
    .family<GroupStandings, GroupRef>(
      (ref, group) => ref.watch(groupStandingsRepositoryProvider).load(group),
    );
