import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';

/// Previous and next under a list the server gives in pages; nothing when it all fits in one.
class Pager extends StatelessWidget {
  const Pager({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onGo,
  });

  /// From 0.
  final int page;
  final int pageCount;
  final ValueChanged<int> onGo;

  @override
  Widget build(BuildContext context) {
    if (pageCount <= 1) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.m),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.m,
        runSpacing: AppSpacing.s,
        children: [
          OutlinedButton(
            onPressed: page > 0 ? () => onGo(page - 1) : null,
            child: Text(l10n.eventsPrevious),
          ),
          Text(l10n.eventsPageOf(page + 1, pageCount)),
          OutlinedButton(
            onPressed: page + 1 < pageCount ? () => onGo(page + 1) : null,
            child: Text(l10n.eventsNext),
          ),
        ],
      ),
    );
  }
}
