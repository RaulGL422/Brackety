import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error_codes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/club_repository.dart';
import '../../events/data/event_category.dart';
import '../../events/data/event_settings.dart';
import '../../events/data/event_test.dart';
import '../../events/data/test_plays.dart';
import '../../events/state/club_providers.dart';
import '../../grouping/state/grouping_providers.dart';
import '../../league/data/league_repository.dart';
import '../../league/ui/sport_picker.dart';
import 'ordered_picker.dart';
import 'participant_sheet_parts.dart' show SheetCard;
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
        fullscreenDialog: true,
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

  /// Which tests a category plays is said in each test; here only their order.
  Future<void> _order(
    EventCategory category,
    Map<String?, String> names,
  ) async {
    final l10n = AppLocalizations.of(context);
    final picked = await pickInOrder<String>(
      context,
      title: l10n.testsPickTitle(category.name),
      items: category.testIds,
      selected: category.testIds,
      label: (id) => names[id] ?? '',
    );
    if (picked == null || picked.length != category.testIds.length) return;
    await _save(
      () => ref.read(clubRepositoryProvider).saveCategories(widget.eventId, [
        for (final c in widget.settings.categories)
          c.id == category.id ? c.withTests(picked) : c,
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.testsGeneralWarnings, style: text.titleSmall),
        const SizedBox(height: AppSpacing.s),
        WarningReasonsEditor(
          eventId: widget.eventId,
          settings: widget.settings,
        ),
        const SizedBox(height: AppSpacing.l),
        Text(l10n.testsHint, style: text.bodySmall),
        const SizedBox(height: AppSpacing.s),
        RadioGroup<bool>(
          groupValue: widget.settings.severalSports,
          onChanged: (on) {
            if (on != null && !_saving && on != widget.settings.severalSports) {
              _severalSports(on);
            }
          },
          child: Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                RadioListTile<bool>(
                  value: false,
                  title: Text(l10n.eventModeOne),
                  subtitle: Text(l10n.eventModeOneHint),
                ),
                const Divider(height: 1),
                RadioListTile<bool>(
                  value: true,
                  title: Text(l10n.eventModeSeveral),
                  subtitle: Text(l10n.eventModeSeveralHint),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xs),
          child: Text(l10n.eventSeveralSportsHint, style: text.bodySmall),
        ),
        const SizedBox(height: AppSpacing.l),
        SheetCard(
          title: l10n.testsCardTitle,
          children: [
            for (final (i, t) in _tests.indexed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(t.name),
                trailing: const Icon(Icons.chevron_right),
                onTap: _saving ? null : () => _edit(i),
              ),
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
        if (_tests.isNotEmpty)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: widget.settings.wildcards,
            title: Text(l10n.testWildcards),
            subtitle: Text(l10n.testWildcardsHint),
            onChanged: _saving
                ? null
                : (on) => _saveTests(_tests, wildcards: on),
          ),
        if (_tests.isNotEmpty && widget.settings.categories.isNotEmpty)
          ..._byCategory(l10n, text),
      ],
    );
  }

  List<Widget> _byCategory(AppLocalizations l10n, TextTheme text) {
    // A category's own variant plays under its test's name.
    final names = {
      for (final t in [...widget.settings.tests, ...widget.settings.variants])
        t.id: t.name,
    };
    return [
      const SizedBox(height: AppSpacing.m),
      Text(l10n.testsByCategory, style: text.titleSmall),
      Text(l10n.testsByCategoryHint, style: text.bodySmall),
      for (final c in widget.settings.categories)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(c.name),
          subtitle: Text(
            c.testIds.isEmpty
                ? l10n.testsNone
                : [
                    for (final (i, id) in c.testIds.indexed)
                      '${i + 1}. ${names[id] ?? ''}',
                  ].join('  '),
          ),
          trailing: c.testIds.length < 2 ? null : const Icon(Icons.swap_vert),
          onTap: _saving || c.testIds.length < 2
              ? null
              : () => _order(c, names),
        ),
    ];
  }
}
