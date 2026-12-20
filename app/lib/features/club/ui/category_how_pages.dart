import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_category.dart';
import '../../events/data/event_test.dart';
import '../../events/data/settings_input.dart';
import 'category_page_parts.dart';
import 'choice_tile.dart';
import 'participant_sheet_parts.dart' show SheetCard;
import 'podium_fields.dart';
import 'settings_style.dart';

/// The sizes the server accepts for a group.
const _smallestGroup = 2;
const _largestGroup = 8;

/// The inside of each part of «Cómo compite», for its own page.
extension CategoryHowPages on CategoryHow {
  /// The inside of one part, for its own page.
  List<Widget> childrenOf(
    BuildContext context,
    AppLocalizations l10n,
    HowPart part,
  ) => switch (part) {
    HowPart.tests => _tests(context, l10n),
    HowPart.format => _format(context, l10n),
    HowPart.mats => _mats(context, l10n),
    HowPart.podium => _medals(l10n),
    HowPart.ties => _ties(l10n),
  };

  Widget _help(BuildContext context, String text) => Text(
    text,
    style: Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
  );

  List<Widget> _tests(BuildContext context, AppLocalizations l10n) {
    final chosen = chosenTests;
    final ordered = [
      ...chosen,
      for (final t in tests)
        if (!chosen.contains(t)) t,
    ];
    void move(int from, int to) {
      final next = [...testIds];
      next.insert(to, next.removeAt(from));
      onTests(next);
    }

    return [
      SheetCard(
        title: l10n.categoryTestsOrder,
        children: [
          for (final (i, test) in ordered.indexed)
            _testRow(context, l10n, test, i, chosen, move),
        ],
      ),
    ];
  }

  Widget _testRow(
    BuildContext context,
    AppLocalizations l10n,
    EventTest test,
    int i,
    List<EventTest> chosen,
    void Function(int from, int to) move,
  ) {
    return Row(
      key: ValueKey(test.id),
      children: [
        Expanded(
          child: CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              test.name,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: chosen.contains(test)
                ? _variant(context, l10n, test)
                : null,
            value: chosen.contains(test),
            onChanged: (on) => onTests(
              on!
                  ? [...testIds, test.id!]
                  : [
                      ...testIds.where(
                        (id) => baseTestId(id, variants) != test.id,
                      ),
                    ],
            ),
          ),
        ),
        if (chosen.contains(test)) ...[
          IconButton.outlined(
            tooltip: l10n.categoryTestUp(test.name),
            icon: const Icon(Icons.arrow_upward),
            onPressed: i == 0 ? null : () => move(i, i - 1),
          ),
          IconButton.outlined(
            tooltip: l10n.categoryTestDown(test.name),
            icon: const Icon(Icons.arrow_downward),
            onPressed: i == chosen.length - 1 ? null : () => move(i, i + 1),
          ),
        ],
      ],
    );
  }

  /// «Como la prueba · Variante», or that it has its own.
  Widget? _variant(
    BuildContext context,
    AppLocalizations l10n,
    EventTest test,
  ) {
    final edit = onVariant;
    final own = variants.any(
      (v) => v.variantOf == test.id && testIds.contains(v.id),
    );
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.xs,
      children: [
        Text(own ? l10n.categoryTestOwn : l10n.categoryTestAsIs),
        if (edit != null)
          TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, AppSizes.touchTarget),
            ),
            onPressed: () => edit(test.id!),
            child: Text(l10n.testVariant),
          ),
      ],
    );
  }

  List<Widget> _choice(
    String mine,
    String mineHint,
    String events,
    String eventsHint,
    bool own,
    ValueChanged<bool> onOwn,
  ) => [
    SheetCard(
      children: [
        RadioGroup<bool>(
          groupValue: own,
          onChanged: (v) => onOwn(v!),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ChoiceTile<bool>(
                value: false,
                title: events,
                hint: eventsHint,
                selected: !own,
              ),
              ChoiceTile<bool>(
                value: true,
                title: mine,
                hint: mineHint,
                selected: own,
              ),
            ],
          ),
        ),
      ],
    ),
  ];

  List<Widget> _format(BuildContext context, AppLocalizations l10n) => [
    ..._choice(
      l10n.categoryFormatOwn,
      l10n.categoryFormatOwnHint,
      l10n.categoryAsEvent,
      sizesText(l10n, 3, 5, false),
      ownFormat,
      onOwnFormat,
    ),
    if (ownFormat) ...[
      const SizedBox(height: AppSpacing.l),
      _ownFormatCard(context, l10n),
    ],
    if (withoutTests) ...[
      const SizedBox(height: AppSpacing.l),
      _lengthCard(l10n),
    ],
  ];

  Widget _ownFormatCard(BuildContext context, AppLocalizations l10n) {
    int matches(int size) => size * (size - 1) ~/ 2 * (returnLeg ? 2 : 1);
    Widget size(String label, int value, ValueChanged<int> onChanged) =>
        PillStepper(
          label: label,
          value: value,
          text: '$value',
          min: _smallestGroup,
          max: _largestGroup,
          lessTooltip: l10n.categoryGroupLess(label),
          moreTooltip: l10n.categoryGroupMore(label),
          onChanged: onChanged,
        );
    return SheetCard(
      title: l10n.categoryFormatOwnTitle,
      children: [
        _formatKinds(l10n),
        Wrap(
          spacing: AppSpacing.xl,
          runSpacing: AppSpacing.m,
          children: [
            // The two ends push each other: "from" never goes above "to".
            size(
              l10n.categoryGroupFrom,
              minGroup,
              (v) => onGroups(v, v > maxGroup ? v : maxGroup, returnLeg),
            ),
            size(
              l10n.categoryGroupTo,
              maxGroup,
              (v) => onGroups(v < minGroup ? v : minGroup, v, returnLeg),
            ),
          ],
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(l10n.categoryReturnLeg),
          value: returnLeg,
          onChanged: (on) => onGroups(minGroup, maxGroup, on!),
        ),
        _help(
          context,
          l10n.categoryMatchesBySize(matches(3), matches(4), matches(5)),
        ),
      ],
    );
  }

  Widget _formatKinds(AppLocalizations l10n) => RadioGroup<bool>(
    groupValue: true,
    onChanged: (_) {},
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChoiceTile<bool>(
          value: true,
          title: l10n.categoryFormatGroupsTitle,
          hint: l10n.categoryFormatGroupsHint,
          selected: true,
        ),
        ChoiceTile<bool>(
          value: false,
          title: l10n.categoryFormatElimination,
          hint: l10n.categoryFormatEliminationSoon,
          selected: false,
          enabled: false,
        ),
      ],
    ),
  );

  Widget _lengthCard(AppLocalizations l10n) => SheetCard(
    children: [
      TextFormField(
        controller: length,
        decoration: InputDecoration(
          labelText: l10n.categoryMatchLength,
          helperText: l10n.categoryMatchLengthHint,
          helperMaxLines: 3,
        ),
        keyboardType: TextInputType.datetime,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: (v) =>
            v == null || v.trim().isEmpty || parseMatchLength(v) != null
            ? null
            : l10n.settingsMatchLengthInvalid,
      ),
      // A team category stays editable as one even if the option went off.
      // Teams are always of 2 or 3 (Raul, 2026-11-13): nothing to choose.
      if (teams || teamSize != null)
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.categoryByTeams),
          value: teamSize != null,
          onChanged: onTeams,
        ),
    ],
  );

  List<Widget> _mats(BuildContext context, AppLocalizations l10n) => [
    SheetCard(
      children: [
        RadioGroup<MatMode>(
          groupValue: matMode,
          onChanged: (m) => onMats(m!),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ChoiceTile<MatMode>(
                value: MatMode.own,
                title: l10n.categoryMatsOwn,
                hint: l10n.categoryMatsOwnHint,
                selected: matMode == MatMode.own,
              ),
              ChoiceTile<MatMode>(
                value: MatMode.shared,
                title: l10n.categoryMatsShared,
                hint: l10n.categoryMatsSharedHint,
                selected: matMode == MatMode.shared,
              ),
            ],
          ),
        ),
        _help(context, l10n.categoryMatsLater),
      ],
    ),
  ];

  List<Widget> _medals(AppLocalizations l10n) => [
    ..._choice(
      l10n.categoryPodiumOwn,
      l10n.categoryPrizesOwnHint,
      l10n.categoryAsEvent,
      podiumSummary(l10n, eventPodium),
      ownMedals,
      onOwnMedals,
    ),
    if (ownMedals) ...[
      const SizedBox(height: AppSpacing.l),
      MedalFields(value: podium ?? eventPodium, onChanged: onPodium),
    ],
  ];

  List<Widget> _ties(AppLocalizations l10n) => [
    ..._choice(
      l10n.categoryTiesOwn,
      l10n.categoryTiesOwnHint,
      l10n.categoryTiesEvent,
      tieText(l10n, eventPodium.tie),
      ownTies,
      onOwnTies,
    ),
    if (ownTies) ...[
      const SizedBox(height: AppSpacing.l),
      TieFields(
        framed: true,
        value: podium ?? eventPodium,
        onChanged: onPodium,
      ),
    ],
  ];
}
