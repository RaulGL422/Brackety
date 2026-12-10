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
import '../../events/state/club_providers.dart';
import '../../grouping/state/grouping_providers.dart';
import 'ordered_picker.dart';
import 'test_page.dart';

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

  List<EventTest> get _tests => widget.settings.tests;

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

  Future<void> _saveTests(List<EventTest> next) => _save(
    () => ref.read(clubRepositoryProvider).saveTests(widget.eventId, next),
  );

  Future<void> _edit(int? index) async {
    final initial = index == null
        ? EventTest.blank(widget.settings.scoring)
        : _tests[index];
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
          otherNames: [
            for (final (i, t) in _tests.indexed)
              if (i != index) t.name,
          ],
        ),
      ),
    );
    if (edited == null) return;
    await _saveTests([
      for (final (i, t) in _tests.indexed) i == index ? edited : t,
      if (index == null) edited,
    ]);
  }

  Future<void> _remove(int index) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirmAction(
      context,
      body: l10n.testRemoveConfirm(_tests[index].name),
      confirmLabel: l10n.testRemove,
      destructive: true,
    );
    if (!confirmed) return;
    await _saveTests([
      for (final (i, t) in _tests.indexed)
        if (i != index) t,
    ]);
  }

  Future<void> _assign(EventCategory category) async {
    final l10n = AppLocalizations.of(context);
    final byId = {for (final t in _tests) t.id!: t};
    final picked = await pickInOrder<EventTest>(
      context,
      title: l10n.testsPickTitle(category.name),
      items: _tests,
      selected: [for (final id in category.testIds) ?byId[id]],
      label: (t) => t.name,
    );
    if (picked == null) return;
    final ids = [for (final t in picked) t.id!];
    await _save(
      () => ref.read(clubRepositoryProvider).saveCategories(widget.eventId, [
        for (final c in widget.settings.categories)
          c.id == category.id ? c.withTests(ids) : c,
      ]),
    );
  }

  String _summary(AppLocalizations l10n, EventTest t) => [
    if (t.matchLength == Duration.zero)
      l10n.clockUntimed
    else
      '${t.matchLength.inMinutes}:${(t.matchLength.inSeconds % 60).toString().padLeft(2, '0')}',
    if (t.pointsLimit > 0) l10n.testSummaryLimit(t.pointsLimit),
    l10n.testSummaryActions(t.actions.length),
  ].join(', ');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final names = {for (final t in _tests) t.id: t.name};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.testsHint, style: text.bodySmall),
        for (final (i, t) in _tests.indexed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.name),
            subtitle: Text(_summary(l10n, t)),
            onTap: _saving ? null : () => _edit(i),
            trailing: IconButton(
              tooltip: l10n.testRemove,
              icon: const Icon(Icons.delete_outline),
              onPressed: _saving ? null : () => _remove(i),
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            icon: const Icon(Icons.add),
            label: Text(l10n.testsAdd),
            onPressed: _saving || _tests.length >= _maxTests
                ? null
                : () => _edit(null),
          ),
        ),
        if (_tests.isNotEmpty && widget.settings.categories.isNotEmpty) ...[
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
              trailing: const Icon(Icons.edit_outlined),
              onTap: _saving ? null : () => _assign(c),
            ),
        ],
      ],
    );
  }
}
