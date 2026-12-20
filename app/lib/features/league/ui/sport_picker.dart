import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error_codes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/league_models.dart';
import '../data/league_repository.dart';

/// Opens the list of sports with a search box; returns the [Sport.code] picked. «Crear deporte»
/// adds one of the club's own and picks it.
Future<String?> showSportPicker(
  BuildContext context, {
  required List<Sport> sports,
  required bool playableOnly,
  VoidCallback? onCreated,
}) => Navigator.of(context).push<String>(
  MaterialPageRoute(
    builder: (_) => _SportPicker(sports, playableOnly, onCreated),
  ),
);

class _SportPicker extends ConsumerStatefulWidget {
  const _SportPicker(this.sports, this.playableOnly, this.onCreated);

  final List<Sport> sports;
  final bool playableOnly;

  /// Called once a sport of the club's own is created.
  final VoidCallback? onCreated;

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
      final sport = await ref.read(leagueRepositoryProvider).createSport(name);
      ref.invalidate(sportsProvider);
      widget.onCreated?.call();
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
    return Scaffold(
      appBar: AppBar(title: Text(l10n.sportPickerTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.l),
            children: [
              TextField(
                controller: _search,
                decoration: InputDecoration(
                  hintText: l10n.sportPickerSearch,
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.s),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.tune, size: 18),
                  label: Text(l10n.sportPickerFilters),
                  onPressed: null,
                ),
              ),
              const SizedBox(height: AppSpacing.m),
              _list(l10n, language, shown),
              const SizedBox(height: AppSpacing.m),
              _createBox(l10n),
            ],
          ),
        ),
      ),
    );
  }

  Widget _list(AppLocalizations l10n, String language, List<Sport> shown) =>
      Card.outlined(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.sportPickerCount(shown.length),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                trailing: Text(l10n.sportPickerSorted),
              ),
              if (shown.isEmpty) Text(l10n.sportPickerEmpty),
              for (final s in shown)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    s.available || !widget.playableOnly
                        ? s.name(language)
                        : l10n.setupSportNoRules(s.name(language)),
                  ),
                  subtitle: s.available || !widget.playableOnly
                      ? Text(l10n.sportPickerRules)
                      : null,
                  trailing: const Icon(Icons.chevron_right),
                  enabled: s.available || !widget.playableOnly,
                  onTap: () => Navigator.of(context).pop(s.code),
                ),
            ],
          ),
        ),
      );

  Widget _createBox(AppLocalizations l10n) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border.all(color: Theme.of(context).colorScheme.outline),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s,
        children: _createSection(l10n),
      ),
    ),
  );

  List<Widget> _createSection(AppLocalizations l10n) => [
    if (!_creating) ...[
      Text(
        l10n.sportPickerMissingTitle,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      Text(l10n.sportPickerMissingBody),
      const SizedBox(height: AppSpacing.s),
      OutlinedButton(
        onPressed: () => setState(() => _creating = true),
        child: Text(l10n.sportPickerCreate),
      ),
    ] else ...[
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
  ];
}
