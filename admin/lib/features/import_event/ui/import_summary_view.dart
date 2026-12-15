import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../data/import_event_api.dart';

/// «Lo que entra / Lo que se queda fuera»: what the package brings, side by side (stacked on a phone).
class ImportSummaryView extends StatelessWidget {
  const ImportSummaryView(this.s, {super.key});

  final ImportSummary s;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final compact = WindowSize.of(context) == WindowSize.compact;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    Widget box(String title, List<String> lines, {required bool filled}) =>
        Container(
          padding: const EdgeInsets.all(AppSpacing.l),
          decoration: BoxDecoration(
            color: filled ? scheme.surfaceContainer : null,
            border: filled ? null : Border.all(color: scheme.outlineVariant),
            borderRadius: BorderRadius.circular(AppRadius.m),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Text(title, style: text.titleSmall),
              for (final line in lines) Text(line),
            ],
          ),
        );
    final comes = box(l10n.importComes, [
      l10n.importCategories(s.categories.length, s.categories.join(', ')),
      l10n.importTests(s.tests, s.testRulebooks),
      l10n.importMats(s.mats),
      l10n.importRules,
      if (s.rulebook) l10n.importRulebook,
    ], filled: true);
    final stays = box(l10n.importStays, [
      l10n.importParticipants(s.participants),
      l10n.importStaff(s.staff),
      l10n.importClubs(s.organizations),
      if (s.results) l10n.importResults,
      if (!s.rulebook) l10n.importRulebookMissing,
    ], filled: false);
    return compact
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.m,
            children: [comes, stays],
          )
        : IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.m,
              children: [
                Expanded(child: comes),
                Expanded(child: stays),
              ],
            ),
          );
  }
}

/// An error said in place, read out by screen readers.
class ImportAlert extends StatelessWidget {
  const ImportAlert(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(AppRadius.m),
        ),
        child: Text(message, style: TextStyle(color: scheme.onErrorContainer)),
      ),
    );
  }
}

/// The event is made: what it is, and where to go next («Ver el evento» returns its id).
class ImportDone extends StatelessWidget {
  const ImportDone({
    super.key,
    required this.email,
    required this.name,
    required this.date,
    required this.created,
    required this.onAgain,
  });

  final String email;
  final String name;
  final DateTime date;
  final ImportSummary created;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.l,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.m,
          children: [
            const Icon(Icons.check_circle_outline, size: 28),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs,
                children: [
                  Text(
                    l10n.importDone(email),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(l10n.importDoneDetail(name, date)),
                ],
              ),
            ),
          ],
        ),
        if (!created.rulebook) Text(l10n.importDoneRulebook),
        Wrap(
          spacing: AppSpacing.m,
          runSpacing: AppSpacing.s,
          children: [
            FilledButton(
              onPressed: () => Navigator.pop(context, created.eventId),
              child: Text(l10n.importSeeEvent),
            ),
            OutlinedButton(onPressed: onAgain, child: Text(l10n.importAnother)),
          ],
        ),
      ],
    );
  }
}

/// «Cancelar» and «Crear evento en …», which waits for everything ([email] null until then).
class ImportFooter extends StatelessWidget {
  const ImportFooter({
    super.key,
    required this.email,
    required this.creating,
    required this.onCreate,
  });

  final String? email;
  final bool creating;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.l,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s,
        children: [
          if (email == null) Text(l10n.importMissing),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.m,
            runSpacing: AppSpacing.s,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.importCancel),
              ),
              FilledButton.icon(
                icon: creating
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add),
                label: Text(
                  creating
                      ? l10n.importCreating
                      : email != null
                      ? l10n.importCreateFor(email!)
                      : l10n.importCreate,
                ),
                onPressed: email != null && !creating ? onCreate : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
