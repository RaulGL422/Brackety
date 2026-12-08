import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error_codes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/club_repository.dart';
import '../../events/data/event_category.dart';
import '../../events/data/podium_rules.dart';
import '../../events/data/settings_input.dart';
import '../../events/state/club_providers.dart';
import '../../grouping/state/grouping_providers.dart';
import 'category_groups_field.dart';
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
  });

  final String eventId;
  final List<EventCategory> categories;

  /// «Categorías por equipos» is on: a category may be a team one.
  final bool teams;

  /// «Elegir por categoría cómo van a los tapices» is on: a category may spread its matches.
  final bool sharedMats;

  /// What a category without its own follows, and where its own starts from.
  final PodiumRules eventPodium;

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
      builder: (_) => _CategoryDialog(
        initial: index == null ? null : _categories[index],
        teams: widget.teams,
        sharedMats: widget.sharedMats,
        eventPodium: widget.eventPodium,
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

class _CategoryDialog extends StatefulWidget {
  const _CategoryDialog({
    this.initial,
    required this.teams,
    required this.sharedMats,
    required this.eventPodium,
  });

  final EventCategory? initial;
  final bool teams;
  final bool sharedMats;
  final PodiumRules eventPodium;

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _min = TextEditingController(
    text: widget.initial?.minAge.toString(),
  );
  late final _max = TextEditingController(
    text: widget.initial?.maxAge.toString(),
  );
  late var _teamSize = widget.initial?.teamSize;
  // A new category: groups of 3 to 5, always, in case some are left over (Raul, 2026-11-30).
  late var _minGroup = widget.initial?.minGroupSize ?? 3;
  late var _maxGroup = widget.initial?.maxGroupSize ?? 5;
  late var _returnLeg = widget.initial?.returnLeg ?? false;
  late var _matMode = widget.initial?.matMode ?? MatMode.own;
  late var _podium = widget.initial?.podium;
  late final _length = TextEditingController(
    text: switch (widget.initial?.matchLength) {
      final Duration length => formatMatchLength(length),
      null => '',
    },
  );

  @override
  void dispose() {
    _name.dispose();
    _min.dispose();
    _max.dispose();
    _length.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.of(context).pop(
      EventCategory(
        id: widget.initial?.id,
        name: _name.text.trim(),
        minAge: int.parse(_min.text),
        maxAge: int.parse(_max.text),
        teamSize: _teamSize,
        minGroupSize: _minGroup,
        maxGroupSize: _maxGroup,
        returnLeg: _returnLeg,
        matchLength: _length.text.trim().isEmpty
            ? null
            : parseMatchLength(_length.text),
        testIds: widget.initial?.testIds ?? const [],
        matMode: _matMode,
        podium: _podium,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? required(String? v) =>
        v == null || v.trim().isEmpty ? l10n.fieldRequired : null;
    String? age(String? v) {
      final n = int.tryParse(v ?? '');
      return n == null || n > 120 ? l10n.fieldRequired : null;
    }

    return AlertDialog(
      scrollable: true,
      actionsOverflowDirection: VerticalDirection.up,
      actionsOverflowButtonSpacing: 8,
      title: Text(
        widget.initial == null ? l10n.categoryAdd : l10n.categoryEdit,
      ),
      // Wide enough for the age labels; narrower screens shrink it to fit.
      content: SizedBox(
        width: 520,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _name,
                  // No counter: it would sit on the age labels just below.
                  decoration: InputDecoration(
                    labelText: l10n.categoryNameLabel,
                    counterText: '',
                  ),
                  maxLength: 40,
                  validator: required,
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _min,
                        decoration: InputDecoration(
                          labelText: l10n.categoryMinAge,
                          suffixText: l10n.categoryAgeSuffix,
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: age,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: TextFormField(
                        controller: _max,
                        decoration: InputDecoration(
                          labelText: l10n.categoryMaxAge,
                          suffixText: l10n.categoryAgeSuffix,
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) {
                          final error = age(v);
                          if (error != null) return error;
                          final min = int.tryParse(_min.text);
                          return min != null && min > int.parse(v!)
                              ? l10n.categoryAgesInvalid
                              : null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.m),
                TextFormField(
                  controller: _length,
                  decoration: InputDecoration(
                    labelText: l10n.categoryMatchLength,
                    helperText: l10n.categoryMatchLengthHint,
                    helperMaxLines: 3,
                  ),
                  keyboardType: TextInputType.datetime,
                  validator: (v) =>
                      v == null ||
                          v.trim().isEmpty ||
                          parseMatchLength(v) != null
                      ? null
                      : l10n.settingsMatchLengthInvalid,
                ),
                // A team category stays editable as one even if the option went off.
                if (widget.teams || _teamSize != null)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.categoryByTeams),
                    value: _teamSize != null,
                    onChanged: (on) =>
                        setState(() => _teamSize = on ? 3 : null),
                  ),
                // Teams are always of 2 or 3 (Raul, 2026-11-13): nothing to choose.
                CategoryGroupsField(
                  min: _minGroup,
                  max: _maxGroup,
                  returnLeg: _returnLeg,
                  onChanged: (min, max, returnLeg) => setState(() {
                    _minGroup = min;
                    _maxGroup = max;
                    _returnLeg = returnLeg;
                  }),
                ),
                // A spread category kept its choice if the option went off: still shown to undo it.
                if (widget.sharedMats || _matMode == MatMode.shared) ...[
                  const Divider(height: AppSpacing.xl),
                  _Choice<MatMode>(
                    label: l10n.categoryMats,
                    value: _matMode,
                    options: {
                      MatMode.own: l10n.categoryMatsOwn,
                      MatMode.shared: l10n.categoryMatsShared,
                    },
                    hint:
                        '${_matMode == MatMode.shared ? l10n.categoryMatsSharedHint : l10n.categoryMatsOwnHint} '
                        '${l10n.categoryMatsLater}',
                    onChanged: (m) => setState(() => _matMode = m),
                  ),
                ],
                const Divider(height: AppSpacing.xl),
                _Choice<bool>(
                  label: l10n.categoryPodium,
                  value: _podium != null,
                  options: {
                    false: l10n.categoryPodiumEvent,
                    true: l10n.categoryPodiumOwn,
                  },
                  onChanged: (own) =>
                      setState(() => _podium = own ? widget.eventPodium : null),
                ),
                if (_podium case final podium?) ...[
                  const SizedBox(height: AppSpacing.m),
                  PodiumFields(
                    framed: false,
                    value: podium,
                    onChanged: (p) => setState(() => _podium = p),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(CoreLocalizations.of(context).cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.ok)),
      ],
    );
  }
}

/// A titled choice of two, as segments; [hint] says what the chosen one does.
class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.hint,
  });

  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: [
        Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        SegmentedButton<T>(
          segments: [
            for (final MapEntry(:key, :value) in options.entries)
              ButtonSegment(value: key, label: Text(value)),
          ],
          selected: {value},
          onSelectionChanged: (s) => onChanged(s.single),
        ),
        if (hint case final hint?)
          Text(
            hint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
