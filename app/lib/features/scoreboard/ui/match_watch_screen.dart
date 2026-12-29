import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';
import '../../events/ui/blocked_event.dart';
import '../../match/data/match_view.dart';
import '../../match/ui/mat_label.dart';
import '../state/match_review.dart';
import 'match_watch.dart';
import 'review_panel.dart';

/// A match seen by the club or a helper, full screen (Raul, 2026-12-10): both corners big enough to
/// read from the stands, the clock under them and «Lo último» beside them (below on a phone). When
/// another match starts on the mat, a band offers to go to it; it never jumps on its own. In
/// review, what the phone sent and, for whoever resolves reviews, the buttons to apply or discard it.
class MatchWatchScreen extends ConsumerWidget {
  const MatchWatchScreen({super.key, required this.matchId});

  final String matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = watchedMatchProvider(matchId);
    final match = ref.watch(provider);
    return BlockedEventFrame(
      eventId: match.value?.eventId,
      child: Scaffold(
        appBar: AppBar(
          leading: UpButton(
            label: match.value == null
                ? l10n.eventsTitle
                : matLabel(l10n, match.value!.matNumber),
            fallback: match.value?.matId == null
                ? '/'
                : '/club/mats/${match.value!.matId}?number=${match.value!.matNumber}',
          ),
          leadingWidth: UpButton.leadingWidth(context),
          title: Text(switch (match.value) {
            final view? => l10n.scoreboardTitle(
              matLabel(l10n, view.matNumber),
              view.groupNumber,
            ),
            null => l10n.timeline,
          }),
        ),
        persistentFooterButtons: switch (match.value) {
          MatchView(review: _?, eventId: final eventId?)
              when ref
                  .watch(myPermissionsProvider(eventId))
                  .contains(EventPermission.reviews) =>
            [ReviewButtons(matchId: matchId)],
          _ => null,
        },
        body: AsyncView(
          value: match,
          onRetry: () => ref.invalidate(provider),
          data: (view) => MatchWatch(view: view),
        ),
      ),
    );
  }
}
