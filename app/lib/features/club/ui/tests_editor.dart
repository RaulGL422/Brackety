import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error_codes.dart';
import '../../../core/sheet_card.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/club_repository.dart';
import '../../events/data/event_settings.dart';
import '../../events/data/event_test.dart';
import '../../events/data/test_plays.dart';
import '../../events/state/club_providers.dart';
import '../../grouping/state/grouping_providers.dart';
import '../../league/data/league_repository.dart';
import '../../league/ui/sport_picker.dart';
import 'choice_tile.dart';
import 'test_from_sport.dart';
import 'test_page.dart';
import 'warning_reasons_editor.dart';

/// The event's tests (Trofeo de Navidad, docs/producto/competicion-2026-12-20.md) and which
/// each category plays, in order. Every change is saved at once, as the categories.
class TestsEditor extends ConsumerStatefulWidget {
  const TestsEditor({super.key, required this.eventId, required this.settings});

  final String eventId;
  final EventSettings settings;

  @override
  ConsumerState<TestsEditor> createState() => _TestsEditorState();
}

class _TestsEditorState extends ConsumerState<TestsEditor> {
  var _saving = false;

  /// As the server allows (TestsRequest).
  static const _maxTests = 20;

  /// With who plays each and how, as the test page edits them.
  late var _tests = testsWithPlays(widget.settings);

  @override
  void didUpdateWidget(covariant TestsEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    _tests = testsWithPlays(widget.settings);
  }

  Future<void> _save(Future<void> Function() request) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    final savedText = CoreLocalizations.of(context).saved;
    setState(() => _saving = true);
    try {
      await request();
      ref
        ..invalidate(eventSettingsProvider(widget.eventId))
        ..invalidate(categoriesProvider(widget.eventId));
      toasts.show(savedText, duration: const Duration(seconds: 1));
    } on DioException catch (e) {
      toasts.show(errorMessage(l10n, e, l10n.saveError), kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveTests(List<EventTest> next, {bool? wildcards}) => _save(
    () => ref
        .read(clubRepositoryProvider)
        .saveTests(widget.eventId, next, wildcards: wildcards),
  );

  Future<void> _severalSports(bool on) => _save(
    () => ref
        .read(clubRepositoryProvider)
        .saveOptions(widget.eventId, widget.settings, severalSports: on),
  );

  Future<void> _edit(int? index) async {
    var initial = index == null
        ? EventTest.blank(widget.settings.scoring)
        : _tests[index];
    if (index == null && widget.settings.severalSports) {
      final sports = await ref.read(sportsProvider.future);
      if (!mounted) return;
      final code = await showSportPicker(
        context,
        sports: sports,
        playableOnly: true,
        onCreated: () => ref.invalidate(sportsProvider),
      );
      final sport = sports.where((s) => s.code == code).firstOrNull;
      if (sport == null || !mounted) return;
      initial = testFromSport(
        sport,
        Localizations.localeOf(context).languageCode,
      );
    }
    final edited = await Navigator.of(context).push<EventTest>(
      MaterialPageRoute(
        builder: (_) => TestPage(
          initial: initial,
          eventId: widget.eventId,
          eventRest: widget.settings.minRest,
          eventReasons:
              widget.settings.ownWarningReasons ??
              widget.settings.sportWarningReasons,
          categories: [
            for (final c in widget.settings.categories)
              (key: c.id!, label: c.name),
          ],
          otherNames: [
            for (final (i, t) in _tests.indexed)
              if (i != index) t.name,
          ],
          onRemove: index == null ? null : () => _remove(index),
        ),
      ),
    );
    if (edited == null) return;
    await _saveTests([
      for (final (i, t) in _tests.indexed) i == index ? edited : t,
      if (index == null) edited,
    ]);
  }

  /// True when it was removed.
  Future<bool> _remove(int index) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirmAction(
      context,
      body: l10n.testRemoveConfirm(_tests[index].name),
      confirmLabel: l10n.testRemove,
      destructive: true,
    );
    if (!confirmed) return false;
    await _saveTests([
      for (final (i, t) in _tests.indexed)
        if (i != index) t,
    ]);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetCard(
          title: l10n.testsGeneralWarnings,
          children: [
            WarningReasonsEditor(
              eventId: widget.eventId,
              settings: widget.settings,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.l),
        SheetCard(
          title: l10n.eventModeTitle,
          children: [
            RadioGroup<bool>(
              groupValue: widget.settings.severalSports,
              onChanged: (on) {
                if (on != null &&
                    !_saving &&
                    on != widget.settings.severalSports) {
                  _severalSports(on);
                }
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (on, title, hint) in [
                    (false, l10n.eventModeOne, l10n.eventModeOneHint),
                    (true, l10n.eventModeSeveral, l10n.eventModeSeveralHint),
                  ])
                    ChoiceTile<bool>(
                      value: on,
                      title: title,
                      hint: hint,
                      selected: widget.settings.severalSports == on,
                    ),
                ],
              ),
            ),
            Text(l10n.eventSeveralSportsHint, style: text.bodySmall),
          ],
        ),
        const SizedBox(height: AppSpacing.l),
        SheetCard(
          title: l10n.testsCardTitle,
          children: [
            for (final (i, t) in _tests.indexed) ...[
              if (i > 0) const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  t.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: _saving ? null : () => _edit(i),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.m),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            icon: const Icon(Icons.add),
            label: Text(l10n.testsAdd),
            onPressed: _saving || _tests.length >= _maxTests
                ? null
                : () => _edit(null),
          ),
        ),
        if (_tests.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.l),
          _wildcards(l10n),
        ],
      ],
    );
  }

  Widget _wildcards(AppLocalizations l10n) => SheetCard(
    children: [
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        value: widget.settings.wildcards,
        title: Text(l10n.testWildcards),
        subtitle: Text(l10n.testWildcardsHint),
        onChanged: _saving ? null : (on) => _saveTests(_tests, wildcards: on),
      ),
    ],
  );
}
