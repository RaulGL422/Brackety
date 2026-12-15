import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error_codes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/club_repository.dart';
import '../../events/data/event_category.dart';
import '../../events/data/podium_rules.dart';
import '../../events/data/settings_input.dart';
import '../../events/state/club_providers.dart';
import '../../grouping/state/grouping_providers.dart';
import 'category_dialog.dart';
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
  });

  final String eventId;
  final List<EventCategory> categories;

  /// «Categorías por equipos» is on: a category may be a team one.
  final bool teams;

  /// «Elegir por categoría cómo van a los tapices» is on: a category may spread its matches.
  final bool sharedMats;

  /// What a category without its own follows, and where its own starts from.
  final PodiumRules eventPodium;

  /// See [CategoryDialog.format].
  final bool format;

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

  Future<void> _save(List<EventCategory> next) async {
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
    } on DioException catch (e) {
      toasts.show(
        errorMessage(l10n, e, switch (e.response?.statusCode) {
          409 => l10n.categoriesInUse,
          400 => l10n.categoriesInvalid,
          _ => l10n.saveError,
        }),
        kind: ToastKind.error,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _edit(int? index) async {
    final edited = await showDialog<EventCategory>(
      context: context,
      builder: (_) => CategoryDialog(
        initial: index == null ? null : _categories[index],
        teams: widget.teams,
        eventPodium: widget.eventPodium,
        format: widget.format,
        taken: [
          for (final (i, c) in _categories.indexed)
            if (i != index) c,
        ],
      ),
    );
    if (edited == null) return;
    await _save(
      index == null
          ? [..._categories, edited]
          : ([..._categories]..[index] = edited),
    );
  }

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, c) in _categories.indexed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.categoryRange(c.name, c.minAge, c.maxAge)),
            subtitle: Text(
              '${c.isTeam ? l10n.categoryTeams : l10n.categoryIndividual}'
              ' · ${_groups(l10n, c)}'
              '${c.matchLength == null ? '' : ' · ${l10n.categoryOwnLength(formatMatchLength(c.matchLength!))}'}'
              '\n${_matsAndPodium(l10n, c)}',
            ),
            onTap: _saving ? null : () => _edit(i),
            trailing: IconButton(
              tooltip: l10n.categoryRemove,
              icon: const Icon(Icons.delete_outline),
              onPressed: _saving || _categories.length == 1
                  ? null
                  : () => _save([..._categories]..removeAt(i)),
            ),
          ),
        TextButton.icon(
          icon: const Icon(Icons.add),
          label: Text(l10n.categoryAdd),
          onPressed: _saving ? null : () => _edit(null),
        ),
      ],
    );
  }
}
