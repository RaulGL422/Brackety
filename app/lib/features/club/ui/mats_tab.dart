import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/mat_overview.dart';
import '../../events/data/my_event.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import 'mat_add_remove.dart';
import 'mat_card.dart';
import 'mat_rows.dart';

/// «Tapices» (docs/producto/panel-club-rediseno.md, 4): everything to set the mats up, together.
/// Who mat managers each one (saved on choosing), putting one out of use or back, moving groups between
/// them, adding or removing mats and recovering a device that lost the network.
class MatsTab extends ConsumerWidget {
  const MatsTab({super.key, required this.eventId, this.embedded = false});

  final String eventId;

  /// Inside a page of Ajustes, which scrolls and has its own title.
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(myEventProvider(eventId)).value;
    final isClub = me?.isClub ?? false;
    final overview = ref.watch(matsOverviewProvider(eventId));
    final settings = isClub
        ? ref.watch(eventSettingsProvider(eventId)).value
        : null;
    final mats = overview.value ?? const <MatOverview>[];
    final count = settings?.managersByMat.length ?? mats.length;
    final movesGroups =
        (me?.changes(EventPermission.moveGroups) ?? false) &&
        me?.phaseState != PhaseState.notStarted;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (movesGroups) _MoveGroups(eventId: eventId),
        if (embedded && settings != null)
          MatRows(eventId: eventId, settings: settings, mats: mats)
        else
          _TwoColumns(
            children: [
              for (var i = 0; i < count; i++)
                MatCard(
                  eventId: eventId,
                  number: i + 1,
                  overview: mats.where((m) => m.number == i + 1).firstOrNull,
                  settings: settings,
                ),
            ],
          ),
        if (settings != null) ...[
          const SizedBox(height: AppSpacing.m),
          MatAddRemove(eventId: eventId, settings: settings),
          if (embedded) ...[
            const SizedBox(height: AppSpacing.m),
            Text(
              AppLocalizations.of(context).matsRowsNote,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ],
    );
    if (embedded) return content;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.l),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: content,
          ),
        ),
      ],
    );
  }
}

/// To move groups between mats, once the event has started.
class _MoveGroups extends StatelessWidget {
  const _MoveGroups({required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.l),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: FilledButton.tonalIcon(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, AppSizes.touchTarget),
        ),
        icon: const Icon(Icons.swap_horiz),
        label: Text(AppLocalizations.of(context).matsMoveGroups),
        onPressed: () => context.push('/events/$eventId/mat-groups'),
      ),
    ),
  );
}

/// Two cards a row when there is room for them.
class _TwoColumns extends StatelessWidget {
  const _TwoColumns({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = box.maxWidth >= 720 ? 2 : 1;
      final width = (box.maxWidth - AppSpacing.l * (columns - 1)) / columns;
      return Wrap(
        spacing: AppSpacing.l,
        runSpacing: AppSpacing.l,
        children: [for (final c in children) SizedBox(width: width, child: c)],
      );
    },
  );
}
