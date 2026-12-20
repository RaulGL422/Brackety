import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../events/data/my_event.dart';
import '../../events/data/staff_member.dart';
import '../data/staff_repository.dart';
import '../data/temporary_access.dart';

/// Personal's lists: who runs a mat, the other helpers, and who came by QR but has not signed in yet.
typedef StaffPeople = ({
  List<StaffMember> matManagers,
  List<StaffMember> helpers,
  List<StaffMember> waiting,
});

StaffPeople staffPeople(
  List<StaffMember> staff,
  List<TemporaryAccess> accesses,
) {
  final waiting = {
    for (final a in accesses)
      if (a.waiting && !a.ended) a.accountId,
  };
  bool runsMat(StaffMember m) =>
      m.roles.contains(StaffRole.matManager.wire) ||
      m.permissions.contains(EventPermission.ownMat);
  return (
    matManagers: [
      for (final m in staff)
        if (!waiting.contains(m.id) && runsMat(m)) m,
    ],
    helpers: [
      for (final m in staff)
        if (!waiting.contains(m.id) && !runsMat(m)) m,
    ],
    waiting: [
      for (final m in staff)
        if (waiting.contains(m.id)) m,
    ],
  );
}

/// The QR access [member] came in with, if any; a live one before an ended one.
TemporaryAccess? accessOf(StaffMember member, List<TemporaryAccess> accesses) {
  final theirs = accesses.where((a) => a.accountId == member.id);
  return theirs.where((a) => !a.ended).firstOrNull ?? theirs.firstOrNull;
}

/// Accesses just created or renewed: their link and password come only then, so they wait here
/// for the QR page until the club taps «Listo».
class FreshAccesses extends Notifier<Map<String, TemporaryAccess>> {
  @override
  Map<String, TemporaryAccess> build() => const {};

  void add(TemporaryAccess access) => state = {...state, access.id: access};

  void forget(String accessId) => state = {...state}..remove(accessId);
}

final freshAccessesProvider =
    NotifierProvider<FreshAccesses, Map<String, TemporaryAccess>>(
      FreshAccesses.new,
    );
