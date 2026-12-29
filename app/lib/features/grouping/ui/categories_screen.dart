import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';
import '../../phase/ui/phase_bar.dart';
import '../../rulebook/documents_ui.dart';
import '../state/grouping_providers.dart';
import 'grouping_parts.dart';
import 'waiting_groups.dart';

/// Two tabs: the categories with participants, youngest first (the server sends them in that order),
/// to make groups, and the groups made that wait to be sent to a mat (TR-2).
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  var _toSend = false;

  @override
  Widget build(BuildContext context) {
    final eventId = widget.eventId;
    final l10n = AppLocalizations.of(context);
    final provider = categoriesProvider(eventId);
    // The club comes from its panel («Crear grupos»); a helper, from Mis eventos.
    final me = ref.watch(myEventProvider(eventId)).value;
    final isClub = me?.isClub ?? false;
    // Whoever only forms teams, measures or looks sends no groups.
    final sends = me?.changes(EventPermission.groups) ?? false;
    final waiting = sends
        ? ref.watch(waitingGroupsProvider(eventId)).value?.length ?? 0
        : 0;
    return Scaffold(
      appBar: AppBar(
        leading: isClub
            ? UpButton(
                label: l10n.eventClubPanel,
                fallback: '/events/$eventId/club',
              )
            : UpButton(label: l10n.eventsTitle, fallback: '/'),
        leadingWidth: UpButton.leadingWidth(context),
        title: Text(l10n.categoriesTitle),
        actions: [if (!isClub) DocumentsButton(eventId: eventId)],
      ),
      body: Column(
        children: [
          PhaseBar(eventId: eventId, quietInProgress: true),
          if (sends)
            CountTabs(
              tabs: [
                (l10n.categoriesTitle, ref.watch(provider).value?.length ?? 0),
                (l10n.waitingGroupsTitle, waiting),
              ],
              selected: _toSend ? 1 : 0,
              onChanged: (i) => setState(() => _toSend = i == 1),
            ),
          Expanded(
            child: sends && _toSend
                ? WaitingGroupsView(eventId: eventId)
                : AsyncView(
                    value: ref.watch(provider),
                    onRetry: () => ref.invalidate(provider),
                    data: (categories) => categories.isEmpty
                        ? Center(child: Text(l10n.categoriesEmpty))
                        : RefreshIndicator(
                            onRefresh: () => ref.refresh(provider.future),
                            child: ListView.separated(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.s,
                              ),
                              itemCount: categories.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, i) {
                                final c = categories[i];
                                final done =
                                    c.participants > 0 &&
                                    c.grouped == c.participants;
                                return ListTile(
                                  title: Text(c.name),
                                  subtitle: Text(
                                    c.isTeam
                                        ? l10n.categoryTeamCounts(
                                            c.participants,
                                            c.teams,
                                            c.grouped,
                                          )
                                        : l10n.categoryCounts(
                                            c.participants,
                                            c.grouped,
                                          ),
                                  ),
                                  leading: Icon(
                                    done
                                        ? Icons.check_circle
                                        : c.isTeam
                                        ? Icons.diversity_3_outlined
                                        : Icons.groups_outlined,
                                    color: done
                                        ? BracketyColors.of(context).success
                                        : null,
                                  ),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () => c.isTeam
                                      ? context.push(
                                          Uri(
                                            path:
                                                '/events/$eventId/categories/${c.id}/teams',
                                            queryParameters: {
                                              'name': c.name,
                                              'size': '${c.teamSize}',
                                            },
                                          ).toString(),
                                        )
                                      : context.push(
                                          '/events/$eventId/categories/${c.id}',
                                          extra: c.name,
                                        ),
                                );
                              },
                            ),
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}
