import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/sheet_card.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_category.dart';
import 'category_division_text.dart';

/// «Por categoría»: which follow the event's medals and which have their own; a row goes to the
/// categories.
class PrizesByCategory extends StatelessWidget {
  const PrizesByCategory({
    super.key,
    required this.eventId,
    required this.categories,
  });

  final String eventId;
  final List<EventCategory> categories;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // One row for the categories of the same ages: its divisions share a page.
    final bands = <(int, int), List<EventCategory>>{};
    for (final c in categories) {
      bands.putIfAbsent((c.minAge, c.maxAge), () => []).add(c);
    }
    return SheetCard(
      title: l10n.prizesPerCategory,
      children: [
        Text(l10n.prizesPerCategoryHint),
        for (final band in bands.values) ...[
          const Divider(height: 1),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(baseNameOf(l10n, band.first)),
            subtitle: Text(
              band.any((c) => c.podium != null)
                  ? l10n.prizesCategoryOwn
                  : l10n.prizesCategoryAsEvent,
            ),
            trailing: const Icon(Icons.chevron_right),
            // shortcut: opens the list, the category page has no address of its own.
            onTap: () =>
                context.go('/events/$eventId/club/settings/categories'),
          ),
        ],
      ],
    );
  }
}
