import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/state/club_providers.dart';

/// "By age" (null) or a category of the event chosen for this participant.
class CategoryChoice extends ConsumerWidget {
  const CategoryChoice({
    super.key,
    required this.eventId,
    required this.value,
    required this.onChanged,
  });

  final String eventId;
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final categories =
        ref.watch(eventSettingsProvider(eventId)).value?.categories ?? [];
    return DropdownButtonFormField<String?>(
      menuMaxHeight: 320,
      initialValue: categories.any((c) => c.id == value) ? value : null,
      decoration: InputDecoration(labelText: l10n.categoryLabel),
      items: [
        DropdownMenuItem(child: Text(l10n.categoryByAge)),
        for (final c in categories)
          DropdownMenuItem(value: c.id, child: Text(c.name)),
      ],
      onChanged: onChanged,
    );
  }
}
