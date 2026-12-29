import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/state/session_controller.dart';
import '../data/reports_repository.dart';

final reportsRepositoryProvider = Provider<ReportsRepository>(
  (ref) => ReportsRepository(ref.watch(apiProvider)),
);

final myReportsProvider = FutureProvider.autoDispose<List<MyReport>>(
  (ref) => ref.watch(reportsRepositoryProvider).mine(),
  retry: (_, _) => null,
);
