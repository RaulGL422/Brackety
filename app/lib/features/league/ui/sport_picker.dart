import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error_codes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../setup/data/setup_repository.dart';
import '../data/league_models.dart';

/// Opens the list of sports with a search box; returns the [Sport.code] picked. «Crear deporte»
/// adds one of the club's own and picks it.
Future<String?> showSportPicker(
  BuildContext context, {
  required List<Sport> sports,
  required bool playableOnly,
}) => showDialog<String>(
  context: context,
  builder: (_) => _SportPicker(sports: sports, playableOnly: playableOnly),
);

class _SportPicker extends ConsumerStatefulWidget {
  const _SportPicker({required this.sports, required this.playableOnly});

  final List<Sport> sports;
  final bool playableOnly;

  @override
  ConsumerState<_SportPicker> createState() => _SportPickerState();
}

class _SportPickerState extends ConsumerState<_SportPicker> {
  final _search = TextEditingController();
  final _name = TextEditingController();
  bool _creating = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _search.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _create(AppLocalizations l10n) async {
    final name = _name.text.trim();
    if (name.length < 2) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final sport = await ref.read(setupRepositoryProvider).createSport(name);
      ref.invalidate(setupSportsProvider);
      if (mounted) Navigator.of(context).pop(sport.code);
    } on DioException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = errorMessage(l10n, e, l10n.saveError);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final needle = _search.text.trim().toLowerCase();
    final shown = [
      for (final s in widget.sports)
        if (s.name(language).toLowerCase().contains(needle)) s,
    ];
    return AlertDialog(
      title: Text(l10n.sportPickerTitle),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _search,
              decoration: InputDecoration(
                labelText: l10n.sportPickerSearch,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.s),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Chip(
                avatar: const Icon(Icons.tune, size: 18),
                label: Text(l10n.sportPickerFilters),
              ),
            ),
            Flexible(
              child: shown.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(AppSpacing.l),
                      child: Text(l10n.sportPickerEmpty),
                    )
                  : ListView(
                      shrinkWrap: true,
                      children: [
                        for (final s in shown)
                          ListTile(
                            title: Text(
                              s.available || !widget.playableOnly
                                  ? s.name(language)
                                  : l10n.setupSportNoRules(s.name(language)),
                            ),
                            enabled: s.available || !widget.playableOnly,
                            onTap: () => Navigator.of(context).pop(s.code),
                          ),
                      ],
                    ),
            ),
            const Divider(),
            if (!_creating)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.sportPickerMissingTitle),
                subtitle: Text(l10n.sportPickerMissingBody),
                trailing: OutlinedButton(
                  onPressed: () => setState(() => _creating = true),
                  child: Text(l10n.sportPickerCreate),
                ),
              )
            else ...[
              TextField(
                controller: _name,
                autofocus: true,
                maxLength: 60,
                decoration: InputDecoration(
                  labelText: l10n.sportPickerName,
                  errorText: _error,
                ),
                onSubmitted: (_) => _create(l10n),
              ),
              FilledButton(
                onPressed: _busy ? null : () => _create(l10n),
                child: Text(l10n.sportPickerCreate),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
