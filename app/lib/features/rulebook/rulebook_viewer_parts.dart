import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../l10n/gen/app_localizations.dart';

/// On wider windows: the page and the zoom.
class RulebookToolbar extends StatelessWidget {
  const RulebookToolbar({
    super.key,
    required this.controller,
    required this.page,
  });

  final PdfViewerController controller;
  final int? page;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        spacing: AppSpacing.s,
        children: [
          if (page case final page?)
            Text(l10n.rulebookPage(page, controller.pageCount)),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.remove),
                tooltip: l10n.rulebookZoomOut,
                onPressed: controller.zoomDown,
              ),
              ListenableBuilder(
                listenable: controller,
                builder: (_, _) =>
                    Text('${(controller.currentZoom * 100).round()} %'),
              ),
              IconButton(
                icon: const Icon(Icons.add),
                tooltip: l10n.rulebookZoomIn,
                onPressed: controller.zoomUp,
              ),
              TextButton.icon(
                icon: const Icon(Icons.width_full_outlined),
                label: Text(l10n.rulebookFitWidth),
                onPressed: () => controller.setZoom(
                  controller.centerPosition,
                  controller.coverScale,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class RulebookSearchBar extends StatelessWidget {
  const RulebookSearchBar({
    super.key,
    required this.query,
    required this.searcher,
    required this.onClose,
  });

  final TextEditingController query;
  final PdfTextSearcher searcher;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = searcher.hasMatches
        ? l10n.rulebookMatches(
            (searcher.currentIndex ?? 0) + 1,
            searcher.matches.length,
          )
        : query.text.isNotEmpty && !searcher.isSearching
        ? l10n.rulebookNoMatches
        : '';
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): onClose},
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.m,
          AppSpacing.s,
          AppSpacing.xs,
          AppSpacing.s,
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: query,
                // On the web with semantics on, a field focused before the tap
                // never receives the typing: there the user taps it first.
                autofocus:
                    !(kIsWeb && SemanticsBinding.instance.semanticsEnabled),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: l10n.rulebookSearch,
                ),
                onChanged: searcher.startTextSearch,
                onSubmitted: (_) => searcher.goToNextMatch(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
              child: Text(count, semanticsLabel: count),
            ),
            IconButton(
              icon: const Icon(Icons.keyboard_arrow_up),
              tooltip: l10n.rulebookPrevMatch,
              onPressed: searcher.hasMatches ? searcher.goToPrevMatch : null,
            ),
            IconButton(
              icon: const Icon(Icons.keyboard_arrow_down),
              tooltip: l10n.rulebookNextMatch,
              onPressed: searcher.hasMatches ? searcher.goToNextMatch : null,
            ),
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: l10n.rulebookSearchClose,
              onPressed: onClose,
            ),
          ],
        ),
      ),
    );
  }
}

/// The PDF's own contents (its bookmarks), when it has them.
class RulebookOutlineMenu extends StatelessWidget {
  const RulebookOutlineMenu({
    super.key,
    required this.outline,
    required this.onPick,
  });

  final List<PdfOutlineNode> outline;
  final ValueChanged<PdfDest> onPick;

  static Iterable<(PdfOutlineNode, int)> _flat(
    List<PdfOutlineNode> nodes, [
    int depth = 0,
  ]) sync* {
    for (final node in nodes) {
      yield (node, depth);
      yield* _flat(node.children, depth + 1);
    }
  }

  @override
  Widget build(BuildContext context) => PopupMenuButton<PdfDest>(
    tooltip: AppLocalizations.of(context).rulebookOutline,
    icon: const Icon(Icons.toc),
    onSelected: onPick,
    itemBuilder: (_) => [
      for (final (node, depth) in _flat(outline))
        PopupMenuItem(
          value: node.dest,
          enabled: node.dest != null,
          child: Padding(
            padding: EdgeInsetsDirectional.only(start: depth * AppSpacing.l),
            child: Text(node.title),
          ),
        ),
    ],
  );
}

/// The scroll thumb with the page on it, in the theme's colours (the default is white in the dark).
class RulebookThumb extends StatelessWidget {
  const RulebookThumb({super.key, required this.page});

  final int? page;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border.all(color: scheme.outline),
        borderRadius: BorderRadius.circular(AppRadius.s),
      ),
      child: Center(
        child: Text('${page ?? ''}', style: TextStyle(color: scheme.onSurface)),
      ),
    );
  }
}

class RulebookLoading extends StatelessWidget {
  const RulebookLoading({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 180,
          child: LinearProgressIndicator(semanticsLabel: label),
        ),
        const SizedBox(height: AppSpacing.m),
        Text(label),
      ],
    ),
  );
}

/// What went wrong, in one sentence, and what to do about it.
class RulebookMessage extends StatelessWidget {
  const RulebookMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.action,
    required this.actionIcon,
    required this.onAction,
    this.hint,
  });

  final IconData icon;
  final String title;
  final String? hint;
  final String action;
  final IconData actionIcon;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: theme.colorScheme.error),
            const SizedBox(height: AppSpacing.m),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            if (hint case final hint?) ...[
              const SizedBox(height: AppSpacing.s),
              Text(hint, textAlign: TextAlign.center),
            ],
            const SizedBox(height: AppSpacing.l),
            FilledButton.icon(
              icon: Icon(actionIcon),
              label: Text(action),
              onPressed: onAction,
            ),
          ],
        ),
      ),
    );
  }
}
