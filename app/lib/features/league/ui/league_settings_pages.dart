import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../data/league_models.dart';
import '../state/league_providers.dart';
import 'league_actions.dart';

/// «Nombre» in the league's settings.
class LeagueNamePage extends ConsumerStatefulWidget {
  const LeagueNamePage({
    super.key,
    required this.eventId,
    required this.league,
  });

  final String eventId;
  final League league;

  @override
  ConsumerState<LeagueNamePage> createState() => _LeagueNamePageState();
}

class _LeagueNamePageState extends ConsumerState<LeagueNamePage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.league.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _name,
            decoration: InputDecoration(labelText: l10n.leagueName),
            maxLength: 120,
            validator: (v) =>
                v == null || v.trim().isEmpty ? l10n.fieldRequired : null,
          ),
          LeagueSaveButton(onSave: _save),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await saveLeague(
      context,
      ref,
      widget.eventId,
      widget.league,
      name: _name.text.trim(),
    );
  }
}

/// A plain box for a page's state: what holds now and, below, why.
class _Box extends StatelessWidget {
  const _Box({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(AppRadius.l),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(body),
        ],
      ),
    );
  }
}

/// «Entrega de premios»: how far it has gone (or when it opens), who may hand them out, and the
/// way into it.
class LeagueDeliveryPage extends ConsumerWidget {
  const LeagueDeliveryPage({
    super.key,
    required this.eventId,
    required this.league,
  });

  final String eventId;
  final League league;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final prizes = ref.watch(leaguePrizesProvider(eventId)).value;
    final total = prizes?.length ?? 0;
    final done = prizes?.where((p) => p.delivered).length ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.m,
      children: [
        if (league.over)
          _Box(
            title: l10n.leaguePrizesProgress(done, total),
            body: l10n.leaguePrizesSub,
          )
        else
          _Box(
            title: l10n.leagueDeliveryOpens,
            body: l10n.leagueDeliveryOpensHint,
          ),
        _Box(
          title: l10n.leagueDeliveryWhoTitle,
          body: l10n.leagueDeliveryWhoClub,
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            icon: const Icon(Icons.redeem_outlined),
            label: Text(l10n.leagueOpenDelivery),
            onPressed: () => context.push('/leagues/$eventId/prizes'),
          ),
        ),
      ],
    );
  }
}

/// «Cerrar la liga»: phases played and prizes handed out, then closing (or opening it again).
class LeagueClosePage extends ConsumerStatefulWidget {
  const LeagueClosePage({
    super.key,
    required this.eventId,
    required this.league,
  });

  final String eventId;
  final League league;

  @override
  ConsumerState<LeagueClosePage> createState() => _LeagueClosePageState();
}

class _LeagueClosePageState extends ConsumerState<LeagueClosePage> {
  var _saving = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final league = widget.league;
    final prizes = ref.watch(leaguePrizesProvider(widget.eventId)).value;
    final total = prizes?.length ?? 0;
    final done = prizes?.where((p) => p.delivered).length ?? 0;
    final played = league.phases
        .where((p) => p.state == PhaseState.finished)
        .length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _line(
          l10n.leagueClosePlayed,
          l10n.leagueOf(played, league.phaseCount),
          played >= league.phaseCount,
        ),
        _line(
          l10n.leagueCloseDelivered,
          l10n.leagueOf(done, total),
          total > 0 && done == total,
        ),
        const SizedBox(height: AppSpacing.m),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: league.closed
              ? OutlinedButton.icon(
                  icon: const Icon(Icons.lock_open_outlined),
                  label: Text(l10n.leagueReopen),
                  onPressed: _saving ? null : () => _close(false, 0),
                )
              : FilledButton.icon(
                  icon: const Icon(Icons.flag_outlined),
                  label: Text(l10n.leagueCloseNow),
                  onPressed: _saving ? null : () => _close(true, total - done),
                ),
        ),
      ],
    );
  }

  Widget _line(String label, String value, bool ok) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(
      ok ? Icons.check_circle : Icons.radio_button_unchecked,
      color: ok ? BracketyColors.of(context).success : null,
    ),
    title: Text(label),
    trailing: Text(value, style: Theme.of(context).textTheme.titleMedium),
  );

  Future<void> _close(bool closed, int undelivered) async {
    setState(() => _saving = true);
    await closeLeague(
      context,
      ref,
      widget.eventId,
      closed: closed,
      undelivered: undelivered,
    );
    if (mounted) setState(() => _saving = false);
  }
}
