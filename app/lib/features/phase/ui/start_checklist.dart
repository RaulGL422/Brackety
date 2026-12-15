import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_settings.dart';
import '../../events/data/measure_rules.dart';
import '../../events/data/my_event.dart';
import '../../events/data/participant.dart';
import '../../events/data/settings_input.dart';

enum CheckKind { done, warning, note, blocked }

/// One line of the start bar; [route]: where it is fixed, for the club.
typedef StartCheck = ({CheckKind kind, String text, String? route});

/// What the event day still needs (docs/producto/montar-evento.md, franja B): all the warnings, at
/// most three lines that are fine. Only the missing privacy contact blocks the start.
List<StartCheck> startChecks(
  AppLocalizations l10n, {
  required String eventId,
  required bool privacyContact,
  EventSettings? settings,
  List<Participant>? participants,
}) {
  final base = '/events/$eventId/club';
  return [
    if (!privacyContact)
      (kind: CheckKind.blocked, text: l10n.checkNoPrivacy, route: null),
    if (participants != null && settings != null)
      ..._entries(l10n, settings, participants, '$base/participants'),
    if (settings != null) ...[
      _rules(l10n, settings, base),
      _mats(l10n, settings, '$base/settings/mats'),
      if (!settings.staff.any(
        (s) => s.permissions.contains(EventPermission.groups),
      ))
        (
          kind: CheckKind.note,
          text: l10n.checkGroupsYou,
          route: '$base/settings/staff',
        ),
    ],
  ];
}

List<StartCheck> _entries(
  AppLocalizations l10n,
  EventSettings settings,
  List<Participant> participants,
  String route,
) {
  if (participants.isEmpty) {
    return [(kind: CheckKind.warning, text: l10n.checkNoEntries, route: route)];
  }
  final categories = settings.categories.length;
  // With one category (or «Todas las edades») everyone fits: nobody is left outside.
  final outside = categories > 1
      ? participants.where((p) => p.categoryName == null).length
      : 0;
  bool required(MeasureRequirement? own, MeasureRequirement sport) =>
      (own ?? sport) == MeasureRequirement.required;
  final noHeight = required(settings.heightChoice, settings.sportHeight)
      ? participants.where((p) => p.heightCm == null).length
      : 0;
  final noWeight = required(settings.weightChoice, settings.sportWeight)
      ? participants.where((p) => p.weightKg == null).length
      : 0;
  return [
    (
      kind: CheckKind.done,
      text: categories > 1
          ? l10n.checkEntriesInCategories(participants.length, categories)
          : l10n.checkEntries(participants.length),
      route: route,
    ),
    if (outside > 0)
      (kind: CheckKind.warning, text: l10n.checkOutside(outside), route: route),
    if (noHeight > 0)
      (
        kind: CheckKind.warning,
        text: l10n.checkNoHeight(noHeight),
        route: route,
      ),
    if (noWeight > 0)
      (
        kind: CheckKind.warning,
        text: l10n.checkNoWeight(noWeight),
        route: route,
      ),
  ];
}

StartCheck _rules(AppLocalizations l10n, EventSettings settings, String base) {
  if (settings.tests.isNotEmpty) {
    final withoutTests = settings.categories
        .where((c) => c.testIds.isEmpty)
        .length;
    return withoutTests > 0
        ? (
            kind: CheckKind.warning,
            text: l10n.checkWithoutTests(withoutTests),
            route: '$base/settings/categories',
          )
        : (
            kind: CheckKind.done,
            text: l10n.checkTests,
            route: '$base/settings/tests',
          );
  }
  final length = formatMatchLength(settings.matchLength);
  final rules = settings.pointsLimit > 0
      ? l10n.checkRules(length, settings.pointsLimit)
      : l10n.checkRulesNoLimit(length);
  return (
    kind: CheckKind.done,
    text: settings.teamCategories
        ? l10n.checkRulesWithTeams(
            rules,
            formatMatchLength(settings.teamMatchLength),
          )
        : rules,
    route: '$base/settings/event',
  );
}

StartCheck _mats(AppLocalizations l10n, EventSettings settings, String route) {
  final missing = [
    for (final (i, matManager) in settings.managersByMat.indexed)
      if (matManager == null) i + 1,
  ];
  final total = settings.managersByMat.length;
  if (missing.isEmpty) {
    return (kind: CheckKind.done, text: l10n.checkMats(total), route: route);
  }
  return (
    kind: CheckKind.warning,
    text: missing.length == total
        ? l10n.checkNoMatManagers
        : l10n.checkMatsWithoutMatManager(missing.length, missing.join(', ')),
    route: route,
  );
}

/// The start bar before the start: the checks and the button, for whoever may start it.
class StartChecklist extends StatelessWidget {
  const StartChecklist({
    super.key,
    required this.checks,
    required this.startLabel,
    required this.onStart,
    required this.canOpen,
  });

  final List<StartCheck> checks;
  final String startLabel;

  /// Null when it cannot start.
  final VoidCallback? onStart;

  /// The lines open where they are fixed: only the club has every page.
  final bool canOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final blocked = checks.any((c) => c.kind == CheckKind.blocked);
    final warned = checks.any((c) => c.kind == CheckKind.warning);
    final (title, foot) = blocked
        ? (l10n.startBlocked, l10n.startFootBlocked)
        : warned
        ? (l10n.startReview, l10n.startFootWarnings)
        : (l10n.startReady, l10n.startFootReady);
    // On top of the panel: never more than half the window, scrolling inside if it needs more.
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height / 2,
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.l,
              AppSpacing.m,
              AppSpacing.l,
              AppSpacing.m,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s,
              children: [
                Text(title, style: theme.textTheme.titleLarge),
                for (final check in checks)
                  _CheckLine(check: check, canOpen: canOpen),
                Wrap(
                  spacing: AppSpacing.l,
                  runSpacing: AppSpacing.s,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    FilledButton(
                      onPressed: blocked ? null : onStart,
                      child: Text(startLabel),
                    ),
                    Text(foot, style: theme.textTheme.bodySmall),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckLine extends StatelessWidget {
  const _CheckLine({required this.check, required this.canOpen});

  final StartCheck check;
  final bool canOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final (icon, color, word) = switch (check.kind) {
      CheckKind.done => (Icons.check, colors.success, l10n.checkDone),
      CheckKind.warning => (
        Icons.warning_amber,
        colors.warning,
        l10n.checkWarning,
      ),
      CheckKind.note => (
        Icons.info_outline,
        scheme.onSurfaceVariant,
        l10n.checkNote,
      ),
      CheckKind.blocked => (Icons.block, scheme.error, l10n.checkBlocked),
    };
    final route = check.route;
    final line = Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s,
        children: [
          Icon(icon, size: 20, color: color),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$word ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: check.text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    if (!canOpen || route == null) return line;
    return InkWell(
      onTap: () => context.go(route),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
        child: Align(alignment: AlignmentDirectional.centerStart, child: line),
      ),
    );
  }
}
