import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error_codes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/category_division.dart';
import '../../events/data/club_repository.dart';
import '../../events/data/division_levels.dart';
import '../../events/data/event_category.dart';
import '../../events/data/event_settings.dart';
import '../../events/data/event_test.dart';
import '../../events/data/mat_overview.dart';
import '../../events/data/participant.dart';
import '../../events/data/podium_rules.dart';
import '../../events/data/test_plays.dart';
import '../../events/state/club_providers.dart';
import '../../grouping/state/grouping_providers.dart';
import 'category_division_text.dart';
import 'category_page.dart';
import 'test_plays_section.dart';

/// The event's categories (docs/modulos/prototipo-f1-equipos.md): age band and whether they
/// compete individually or as teams. Every change is saved at once, as the rest of the settings.
class CategoriesEditor extends ConsumerStatefulWidget {
  const CategoriesEditor({
    super.key,
    required this.eventId,
    required this.categories,
    this.teams = false,
    this.sharedMats = false,
    this.eventPodium = PodiumRules.standard,
    this.format = true,
    this.tests = const [],
    this.variants = const [],
    this.settings,
    this.eventDate,
  });

  final String eventId;
  final List<EventCategory> categories;

  /// «Categorías por equipos» is on: a category may be a team one.
  final bool teams;

  /// «Elegir por categoría cómo van a los tapices» is on: a category may spread its matches.
  final bool sharedMats;

  /// What a category without its own follows, and where its own starts from.
  final PodiumRules eventPodium;

  /// See [CategoryPage.format].
  final bool format;

  /// The event's tests: a category lists the ones it plays.
  final List<EventTest> tests;
  final List<EventTest> variants;

  /// What a variant is edited from.
  final EventSettings? settings;
  final DateTime? eventDate;

  @override
  ConsumerState<CategoriesEditor> createState() => _CategoriesEditorState();
}

class _CategoriesEditorState extends ConsumerState<CategoriesEditor> {
  late var _categories = widget.categories;
  var _saving = false;

  @override
  void didUpdateWidget(CategoriesEditor old) {
    super.didUpdateWidget(old);
    if (old.categories != widget.categories) _categories = widget.categories;
  }

  /// True when it saved.
  Future<bool> _save(List<EventCategory> next) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    final savedText = CoreLocalizations.of(context).saved;
    setState(() => _saving = true);
    try {
      final saved = await ref
          .read(clubRepositoryProvider)
          .saveCategories(widget.eventId, next);
      if (mounted) setState(() => _categories = saved);
      ref
        ..invalidate(eventSettingsProvider(widget.eventId))
        ..invalidate(participantsProvider(widget.eventId))
        ..invalidate(categoriesProvider(widget.eventId));
      toasts.show(savedText, duration: const Duration(seconds: 1));
      return true;
    } on DioException catch (e) {
      toasts.show(
        errorMessage(l10n, e, switch (e.response?.statusCode) {
          409 => l10n.categoriesInUse,
          400 => l10n.categoriesInvalid,
          _ => l10n.saveError,
        }),
        kind: ToastKind.error,
      );
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// The categories of the same ages, in the order they were saved: one band.
  List<List<EventCategory>> get _bands {
    final bands = <List<EventCategory>>[];
    for (final c in _categories) {
      final band = bands
          .where(
            (b) => b.first.minAge == c.minAge && b.first.maxAge == c.maxAge,
          )
          .firstOrNull;
      band == null ? bands.add([c]) : band.add(c);
    }
    return bands;
  }

  /// The band's own version of a test, the same for each of its categories: saved at once, as
  /// the test page does.
  Future<Map<String, List<String>>?> _editVariant(
    List<EventCategory> band,
    String testId,
  ) async {
    final tests = testsWithPlays(widget.settings!);
    final test = tests.firstWhere((t) => t.id == testId);
    final plays = test.plays!;
    final ids = {for (final c in band) c.id!};
    final edited = await editVariant(
      context,
      label: baseNameOf(AppLocalizations.of(context), band.first),
      play:
          plays.where((p) => ids.contains(p.category)).firstOrNull ??
          TestPlay(category: band.first.id!),
      baseActions: test.actions,
    );
    if (edited == null || !mounted) return null;
    final repository = ref.read(clubRepositoryProvider);
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    try {
      await repository.saveTests(widget.eventId, [
        for (final t in tests)
          t.id == testId
              ? t.withPlays(t.format, [
                  for (final p in plays)
                    if (!ids.contains(p.category)) p,
                  for (final id in ids) edited.forCategory(id),
                ])
              : t,
      ]);
      ref.invalidate(eventSettingsProvider(widget.eventId));
      final saved = await ref.read(
        eventSettingsProvider(widget.eventId).future,
      );
      return {
        for (final c in saved.categories)
          if (ids.contains(c.id)) c.id!: c.testIds,
      };
    } on DioException catch (e) {
      toasts.show(errorMessage(l10n, e, l10n.saveError), kind: ToastKind.error);
      return null;
    }
  }

  Future<void> _edit(List<EventCategory>? band) async {
    final old = band ?? const <EventCategory>[];
    final enrolled = _enrolled();
    final edited = await Navigator.of(context).push<List<EventCategory>>(
      MaterialPageRoute(
        builder: (_) => CategoryPage(
          initial: old,
          teams: widget.teams,
          eventPodium: widget.eventPodium,
          format: widget.format,
          enrolled: enrolled,
          tests: widget.tests,
          variants: widget.variants,
          onVariant: old.isNotEmpty && widget.settings != null
              ? (testId) => _editVariant(old, testId)
              : null,
          eventDate: widget.eventDate,
          taken: [
            for (final c in _categories)
              if (!old.contains(c)) c,
          ],
          onRemove: band == null || band.length == _categories.length
              ? null
              : () => _remove(band),
        ),
      ),
    );
    if (edited == null) return;
    final at = old.isEmpty
        ? _categories.length
        : _categories.indexOf(old.first);
    final rest = [
      for (final c in _categories)
        if (!old.contains(c)) c,
    ];
    await _save([...rest.take(at), ...edited, ...rest.skip(at)]);
  }

  Future<bool> _remove(List<EventCategory> band) => _save([
    for (final c in _categories)
      if (!band.contains(c)) c,
  ]);

  Map<String, int> _enrolled() {
    final enrolled = <String, int>{};
    for (final p
        in ref.read(participantsProvider(widget.eventId)).value ??
            const <Participant>[]) {
      if (p.categoryId case final id?) enrolled[id] = (enrolled[id] ?? 0) + 1;
    }
    return enrolled;
  }

  /// «De 4 a 7 años · 3 pruebas · grupos», and a warning when a division is short of people.
  String _hint(
    AppLocalizations l10n,
    List<EventCategory> band,
    Map<String, int> enrolled,
    List<MatOverview> floor,
  ) {
    final c = band.first;
    final names = {for (final b in band) b.name};
    final mats = [
      for (final m in floor)
        if (m.timeline.any((s) => names.contains(s.category))) m.number,
    ];
    return [
      l10n.categoryRowAges(c.minAge, c.maxAge),
      if (widget.tests.isNotEmpty) l10n.categoryRowTests(c.testIds.length),
      c.isTeam ? l10n.categoryTeams : l10n.categoryRowGroups,
      if (c.matMode == MatMode.shared)
        l10n.categoryRowMatsShared
      else if (mats.isNotEmpty)
        l10n.categoryRowMats(mats.length, mats.join(', ')),
      if (levelsOf(band).isNotEmpty &&
          band.any((b) => (enrolled[b.id] ?? 0) < (b.minGroupSize ?? 3)))
        l10n.categoryFewEnrolled,
    ].join(' · ');
  }

  /// «Sexo › Peso»: what divides it.
  String _divisions(AppLocalizations l10n, List<EventCategory> band) =>
      levelsOf(band)
          .map(
            (l) => switch (l.measure) {
              DivisionMeasure.sex => l10n.levelSexChip,
              DivisionMeasure.weight => l10n.levelWeightChip,
              DivisionMeasure.height => l10n.levelHeightChip,
            },
          )
          .join(' › ');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    ref.watch(participantsProvider(widget.eventId));
    final enrolled = _enrolled();
    final floor =
        ref.watch(matsOverviewProvider(widget.eventId)).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (i, band) in _bands.indexed) ...[
                if (i > 0) const Divider(height: 1),
                ListTile(
                  title: Text(
                    baseNameOf(l10n, band.first),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(_hint(l10n, band, enrolled, floor)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: AppSpacing.s,
                    children: [
                      if (_divisions(l10n, band) case final d when d.isNotEmpty)
                        Chip(label: Text(d)),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  onTap: _saving ? null : () => _edit(band),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.m),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            icon: const Icon(Icons.add),
            label: Text(l10n.categoryAdd),
            onPressed: _saving ? null : () => _edit(null),
          ),
        ),
      ],
    );
  }
}
