import 'dart:async';

import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../data/import_event_api.dart';

/// The club account an event belongs to: the chosen one, or a search among those that can have events.
class ClubPicker extends ConsumerStatefulWidget {
  const ClubPicker({
    super.key,
    this.label,
    required this.account,
    required this.onChanged,
    this.fixed = false,
  });

  /// Null: «Cuenta del club».
  final String? label;
  final ClubAccount? account;

  /// Null while another one is being searched.
  final ValueChanged<ClubAccount?> onChanged;

  /// It cannot be changed.
  final bool fixed;

  @override
  ConsumerState<ClubPicker> createState() => _ClubPickerState();
}

class _ClubPickerState extends ConsumerState<ClubPicker> {
  final _search = TextEditingController();
  List<ClubAccount> _matches = const [];
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _searchClubs(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      final found = query.trim().isEmpty
          ? <ClubAccount>[]
          : await ref.read(importEventApiProvider).clubs(query.trim());
      if (mounted) setState(() => _matches = found);
    });
  }

  void _choose(ClubAccount club) {
    _matches = const [];
    _search.clear();
    widget.onChanged(club);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.l,
      children: [
        Text(
          widget.label ?? l10n.importAccount,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        if (widget.account case final account?)
          Row(
            spacing: AppSpacing.m,
            children: [
              const Icon(Icons.groups_outlined),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(account.email),
                    if (account.organization case final organization?)
                      Text(organization, style: muted),
                  ],
                ),
              ),
              if (!widget.fixed)
                TextButton(
                  onPressed: () => widget.onChanged(null),
                  child: Text(l10n.importChangeAccount),
                ),
            ],
          )
        else ...[
          TextField(
            controller: _search,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: l10n.importSearchHint,
              helperText: l10n.importOnlyClubs,
            ),
            onChanged: _searchClubs,
          ),
          for (final club in _matches.take(5))
            ListTile(
              title: Text(club.email),
              subtitle: club.organization == null
                  ? null
                  : Text(club.organization!),
              onTap: () => _choose(club),
            ),
          if (_search.text.trim().isNotEmpty && _matches.isEmpty)
            Text(l10n.importNoClubs, style: muted),
        ],
      ],
    );
  }
}
