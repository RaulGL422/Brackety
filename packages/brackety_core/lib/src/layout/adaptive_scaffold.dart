import 'package:flutter/material.dart';

import '../server_info/app_version.dart';
import 'window_size.dart';

class AdaptiveDestination {
  const AdaptiveDestination({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// Bottom bar on phones, dark side band on tablets and desktop that folds to icons (docs/07-diseno.md).
class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    super.key,
    required this.title,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.body,
    this.actions,
    this.leading,
    this.leadingWidth,
    this.collapsed = false,
    this.onToggleCollapsed,
    this.toggleLabel,
  });

  static const maxContentWidth = 1200.0;

  // NavigationBar caps its label text scale at this (Flutter's _kMaxLabelTextScaleFactor).
  static const _navigationBarMaxTextScale = 1.3;

  final String title;
  final List<AdaptiveDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget body;
  final List<Widget>? actions;
  final Widget? leading;
  final double? leadingWidth;

  /// The side band shows only icons; [onToggleCollapsed] null leaves it always open.
  final bool collapsed;
  final VoidCallback? onToggleCollapsed;
  final String? toggleLabel;

  /// Whether every bottom-bar label fits on one line in its share of the width. If one does
  /// not, the bar shows icons only (the label stays as tooltip and for screen readers): a
  /// wrapped label breaks the bar, and showing only the selected one does not help because it
  /// gets the same width. Measured like [NavigationBar] draws them (its text scale is capped).
  bool _labelsFit(BuildContext context) {
    final theme = Theme.of(context);
    final style =
        theme.navigationBarTheme.labelTextStyle?.resolve(const {
          WidgetState.selected,
        }) ??
        theme.textTheme.labelMedium;
    final room = MediaQuery.sizeOf(context).width / destinations.length;
    final scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: _navigationBarMaxTextScale);
    return destinations.every((d) {
      final painter = TextPainter(
        text: TextSpan(text: d.label, style: style),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width <= room;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = WindowSize.of(context);
    final content = _ConstrainedBody(child: body);

    if (size == WindowSize.compact) {
      return Scaffold(
        appBar: AppBar(
          leading: leading,
          leadingWidth: leadingWidth,
          title: Text(title),
          actions: actions,
        ),
        body: content,
        bottomNavigationBar: NavigationBar(
          labelBehavior: _labelsFit(context)
              ? NavigationDestinationLabelBehavior.alwaysShow
              : NavigationDestinationLabelBehavior.alwaysHide,
          selectedIndex: selectedIndex,
          onDestinationSelected: onSelected,
          destinations: [
            for (final d in destinations)
              NavigationDestination(icon: Icon(d.icon), label: d.label),
          ],
        ),
      );
    }

    return Row(
      children: [
        _band(context),
        Expanded(
          child: Scaffold(
            appBar: AppBar(
              leading: leading,
              leadingWidth: leadingWidth,
              title: Text(title),
              actions: actions,
            ),
            body: content,
          ),
        ),
      ],
    );
  }

  // Dark band at full height, as in the approved design: event name and the fold button on top,
  // the places below, the app version at the foot.
  Widget _band(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = dark ? Colors.black : const Color(0xFF1A1A1A);
    final fg = dark ? const Color(0xFFEDEDED) : Colors.white;
    final open = !collapsed;
    return Material(
      color: bg,
      child: SafeArea(
        right: false,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: open ? 232 : 76,
          padding: EdgeInsets.fromLTRB(open ? 14 : 16, 0, open ? 14 : 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 72,
                child: Row(
                  children: [
                    if (open)
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: fg,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    if (onToggleCollapsed != null)
                      IconButton(
                        icon: Icon(
                          open
                              ? Icons.keyboard_double_arrow_left
                              : Icons.keyboard_double_arrow_right,
                        ),
                        tooltip: toggleLabel,
                        color: fg,
                        style: IconButton.styleFrom(
                          minimumSize: const Size(44, 44),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          side: BorderSide(color: fg.withValues(alpha: .35)),
                        ),
                        onPressed: onToggleCollapsed,
                      ),
                  ],
                ),
              ),
              for (var i = 0; i < destinations.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: _BandItem(
                    destination: destinations[i],
                    selected: i == selectedIndex,
                    open: open,
                    bg: bg,
                    fg: fg,
                    onTap: () => onSelected(i),
                  ),
                ),
              const Spacer(),
              // At the foot of the side panel: which version this device runs.
              if (open)
                Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: Theme.of(context).colorScheme
                        .copyWith(onSurfaceVariant: fg.withValues(alpha: .8)),
                  ),
                  child: const AppVersionText(textAlign: TextAlign.center),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BandItem extends StatelessWidget {
  const _BandItem({
    required this.destination,
    required this.selected,
    required this.open,
    required this.bg,
    required this.fg,
    required this.onTap,
  });

  final AdaptiveDestination destination;
  final bool selected;
  final bool open;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? bg : fg;
    return Semantics(
      selected: selected,
      button: true,
      label: destination.label,
      excludeSemantics: true,
      child: Tooltip(
        message: destination.label,
        child: Material(
          color: selected ? fg : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: onTap,
            child: SizedBox(
              height: 48,
              child: Row(
                mainAxisAlignment: open
                    ? MainAxisAlignment.start
                    : MainAxisAlignment.center,
                children: [
                  if (open) const SizedBox(width: 14),
                  Icon(destination.icon, color: color),
                  if (open) ...[
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        destination.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConstrainedBody extends StatelessWidget {
  const _ConstrainedBody({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AdaptiveScaffold.maxContentWidth,
        ),
        child: child,
      ),
    );
  }
}
