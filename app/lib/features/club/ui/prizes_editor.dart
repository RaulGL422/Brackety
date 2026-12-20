import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/sheet_card.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/club_repository.dart';
import '../../events/data/event_settings.dart';
import '../../events/data/podium_rules.dart';
import '../../events/state/club_providers.dart';
import 'choice_tile.dart';
import 'podium_editor.dart';
import 'prizes_by_category.dart';

/// «Premios»: whether the event gives medals. The event's choice; a category with its own podium
/// rules keeps theirs. Saved at once, as the rest of the settings.
class PrizesEditor extends ConsumerStatefulWidget {
  const PrizesEditor({
    super.key,
    required this.eventId,
    required this.settings,
  });

  final String eventId;
  final EventSettings settings;

  @override
  ConsumerState<PrizesEditor> createState() => _PrizesEditorState();
}

class _PrizesEditorState extends ConsumerState<PrizesEditor> {
  late var _prizes = widget.settings.podium.prizes;
  late var _order = widget.settings.podium.order;
  var _saving = false;

  Future<void> _save(Prizes prizes, [PodiumOrder? order]) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    final savedText = CoreLocalizations.of(context).saved;
    final before = _prizes;
    final beforeOrder = _order;
    setState(() {
      _prizes = prizes;
      _order = order ?? _order;
      _saving = true;
    });
    try {
      await ref
          .read(clubRepositoryProvider)
          .saveOptions(
            widget.eventId,
            widget.settings,
            podium: widget.settings.podium
                .copyWith(prizes: prizes, order: _order)
                .sendable,
          );
      ref.invalidate(eventSettingsProvider(widget.eventId));
      toasts.show(savedText, duration: const Duration(seconds: 1));
    } on DioException {
      if (mounted) {
        setState(() {
          _prizes = before;
          _order = beforeOrder;
        });
      }
      toasts.show(l10n.saveError, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.l,
      children: [
        _howCard(l10n),
        if (_prizes != Prizes.none) ...[
          PodiumEditor(
            eventId: widget.eventId,
            settings: widget.settings,
            ties: false,
          ),
          _orderCard(l10n, text),
          if (widget.settings.categories.isNotEmpty)
            PrizesByCategory(
              eventId: widget.eventId,
              categories: widget.settings.categories,
            ),
        ],
      ],
    );
  }

  Widget _howCard(AppLocalizations l10n) => SheetCard(
    title: l10n.prizesHow,
    children: [
      RadioGroup<Prizes>(
        groupValue: _prizes,
        onChanged: (p) {
          if (p != null && !_saving && p != _prizes) _save(p);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ChoiceTile<Prizes>(
              value: Prizes.none,
              title: l10n.prizesNone,
              hint: l10n.prizesNoneHint,
              selected: _prizes == Prizes.none,
            ),
            ChoiceTile<Prizes>(
              value: Prizes.byGroup,
              title: l10n.prizesByGroup,
              hint: l10n.prizesByGroupHint,
              selected: _prizes == Prizes.byGroup,
            ),
          ],
        ),
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        enabled: false,
        leading: const Icon(Icons.lock_outline),
        title: Text(l10n.prizesByStanding),
        subtitle: Text(l10n.prizesByStandingHint),
      ),
    ],
  );

  Widget _orderCard(AppLocalizations l10n, TextTheme text) => SheetCard(
    title: l10n.prizesOrder,
    children: [
      Text(l10n.prizesOrderHint, style: text.bodySmall),
      TwoChoices(
        first: l10n.prizesOrderLatest,
        firstHint: l10n.prizesOrderLatestHint,
        other: l10n.prizesOrderCategory,
        otherHint: l10n.prizesOrderCategoryHint,
        second: _order == PodiumOrder.byCategory,
        onChanged: (byCategory) {
          if (_saving) return;
          _save(
            _prizes,
            byCategory ? PodiumOrder.byCategory : PodiumOrder.latestFirst,
          );
        },
      ),
    ],
  );
}
