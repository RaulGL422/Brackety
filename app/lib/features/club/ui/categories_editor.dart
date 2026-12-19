import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error_codes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/club_repository.dart';
import '../../events/data/event_category.dart';
import '../../events/data/event_test.dart';
import '../../events/data/participant.dart';
import '../../events/data/podium_rules.dart';
import '../../events/data/settings_input.dart';
import '../../events/state/club_providers.dart';
import '../../grouping/state/grouping_providers.dart';
import 'category_division_text.dart';
import 'category_page.dart';
import 'participant_sheet_parts.dart' show SheetCard;
import 'podium_fields.dart';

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

  Future<void> _edit(int? index) async {
    final edited = await Navigator.of(context).push<List<EventCategory>>(
      MaterialPageRoute(
        builder: (_) => CategoryPage(
          initial: index == null ? null : _categories[index],
          teams: widget.teams,
          eventPodium: widget.eventPodium,
          format: widget.format,
          testNames: index == null
              ? const []
              : [
                  for (final t in widget.tests)
                    if (_categories[index].testIds.contains(t.id)) t.name,
                ],
          taken: [
            for (final (i, c) in _categories.indexed)
              if (i != index) c,
          ],
          onRemove: index == null || _categories.length == 1
              ? null
              : () => _remove(index),
        ),
      ),
    );
    if (edited == null) return;
    await _save(
      index == null
          ? [..._categories, ...edited]
          : ([..._categories]..replaceRange(index, index + 1, edited)),
    );
  }

  Future<bool> _remove(int index) => _save([..._categories]..removeAt(index));

  // A new category has no sizes yet: the server makes it of 4, one leg.
  static String _groups(AppLocalizations l10n, EventCategory c) {
    final min = c.minGroupSize ?? 4;
    final max = c.maxGroupSize ?? 4;
    final sizes = min == max
        ? l10n.categoryGroupSize(max)
        : l10n.categoryGroupSizes(min, max);
    return c.returnLeg ?? false ? '$sizes · ${l10n.categoryReturnLeg}' : sizes;
  }

  // Its mats only while categories may choose them.
  String _matsAndPodium(AppLocalizations l10n, EventCategory c) {
    final podium = switch (c.podium) {
      final own? => l10n.categoryRowPodiumOwn(podiumSummary(l10n, own)),
      null => l10n.categoryRowPodiumEvent,
    };
    if (!widget.sharedMats) return podium;
    final mats = c.matMode == MatMode.shared
        ? l10n.categoryRowMatsShared
        : l10n.categoryMatsOwn;
    return '$mats · $podium';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final enrolled = <String, int>{};
    for (final p
        in ref.watch(participantsProvider(widget.eventId)).value ??
            const <Participant>[]) {
      if (p.categoryId case final id?) enrolled[id] = (enrolled[id] ?? 0) + 1;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetCard(
          children: [
            for (final (i, c) in _categories.indexed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  c.divisions.isEmpty
                      ? l10n.categoryRange(c.name, c.minAge, c.maxAge)
                      : '${c.name} · ${divisionsText(l10n, c.divisions)}',
                  style: theme.textTheme.titleSmall,
                ),
                subtitle: Text(
                  '${l10n.categoryEnrolled(enrolled[c.id] ?? 0)}'
                  ' · ${c.isTeam ? l10n.categoryTeams : l10n.categoryIndividual}'
                  ' · ${_groups(l10n, c)}'
                  '${c.matchLength == null ? '' : ' · ${l10n.categoryOwnLength(formatMatchLength(c.matchLength!))}'}'
                  '\n${_matsAndPodium(l10n, c)}'
                  '${c.divisions.isNotEmpty && (enrolled[c.id] ?? 0) < (c.minGroupSize ?? 3) ? '\n${l10n.categoryFewEnrolled}' : ''}',
                ),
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
            label: Text(l10n.categoryAdd),
            onPressed: _saving ? null : () => _edit(null),
          ),
        ),
      ],
    );
  }
}
