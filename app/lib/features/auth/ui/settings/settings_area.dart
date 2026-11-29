import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/up_button.dart';
import '../../../../l10n/gen/app_localizations.dart';
import 'settings_entry.dart';
import 'settings_section.dart';

export 'settings_entry.dart';

/// «Mi cuenta» and «Ajustes de la app» as drawn on Raul's canvas (2026-11-26): on a phone an index
/// of rows, each opening its page; on a wide window the index stands at the left and the open
/// page at the right.
class SettingsArea extends StatelessWidget {
  const SettingsArea({
    super.key,
    required this.title,
    required this.basePath,
    required this.groups,
    required this.section,
    required this.other,
    this.header,
    this.footer,
  });

  final String title;

  /// `/settings` or `/app-settings`; each page is `<basePath>/<id>`.
  final String basePath;
  final List<SettingsEntryGroup> groups;

  /// The open page's id; null on the index.
  final String? section;

  /// The other settings area, linked under the side index: (its title, its path).
  final (String, String) other;

  /// Above the index: who is signed in.
  final Widget? header;

  /// Under the index: signing out.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = [
      for (final group in groups)
        for (final entry in group.entries)
          if (entry.page != null) entry,
    ];
    final open = pages.where((e) => e.id == section).firstOrNull;
    if (WindowSize.of(context) == WindowSize.expanded) {
      return _WideArea(area: this, open: open ?? pages.first);
    }
    if (open == null) {
      return _Page(
        back: (l10n.eventsTitle, '/'),
        title: title,
        children: [
          ?header,
          for (final group in groups) ...[
            for (final entry in group.entries)
              if (entry.inline) entry.page!(context),
            if (group.entries.where((e) => !e.inline).toList() case final rows
                when rows.isNotEmpty)
              SettingsGroup(
                title: group.title,
                children: [_Rows(entries: rows, basePath: basePath)],
              ),
          ],
          ?footer,
        ],
      );
    }
    return _Page(
      back: (title, basePath),
      title: open.title,
      children: [open.page!(context)],
    );
  }
}

class _WideArea extends StatelessWidget {
  const _WideArea({required this.area, required this.open});

  final SettingsArea area;
  final SettingsEntry open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxxl,
            vertical: AppSpacing.l,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Back(label: l10n.eventsTitle, fallback: '/'),
              _Title(area.title),
              const SizedBox(height: AppSpacing.xl),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 280,
                    child: _SideIndex(area: area, open: open),
                  ),
                  const SizedBox(width: AppSpacing.xxxl),
                  Expanded(child: _OpenPage(open)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The open page at the right of a wide window, kept to a readable width.
class _OpenPage extends StatelessWidget {
  const _OpenPage(this.entry);

  final SettingsEntry entry;

  @override
  Widget build(BuildContext context) => Align(
    // Expanded fixes the width: without the Align the page would not keep to its max.
    alignment: AlignmentDirectional.topStart,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppSizes.readingMaxWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              entry.title,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          const SizedBox(height: AppSpacing.l),
          entry.page!(context),
        ],
      ),
    ),
  );
}

/// The index at the left of a wide window: who is in, the groups, and the other area.
class _SideIndex extends StatelessWidget {
  const _SideIndex({required this.area, required this.open});

  final SettingsArea area;
  final SettingsEntry open;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (otherTitle, otherPath) = area.other;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?area.header,
        for (final group in area.groups) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.m,
              AppSpacing.l,
              0,
              AppSpacing.xs,
            ),
            child: Text(
              group.title,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          for (final entry in group.entries)
            _SideItem(
              title: entry.title,
              danger: entry.danger,
              selected: entry.id == open.id,
              onTap: () => _open(context, entry, area.basePath, replace: true),
            ),
        ],
        const Divider(height: AppSpacing.xxl),
        _SideItem(
          title: otherTitle,
          selected: false,
          onTap: () => context.replace(otherPath),
        ),
        if (area.footer case final footer?) ...[
          const SizedBox(height: AppSpacing.l),
          footer,
        ],
      ],
    );
  }
}

class _SideItem extends StatelessWidget {
  const _SideItem({
    required this.title,
    required this.selected,
    required this.onTap,
    this.danger = false,
  });

  final String title;
  final bool selected;
  final bool danger;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = selected
        ? scheme.surface
        : danger
        ? scheme.error
        : scheme.onSurface;
    return Material(
      color: selected ? scheme.onSurface : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.m),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Semantics(
          selected: selected,
          button: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(color: color, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A row opens its page, or does its action (a license page, a link). On a wide window the
/// page takes the open one's place (replace, not go: go would drop the way back to where the
/// user came from); on a phone it goes over the index, which stays for the way back.
void _open(
  BuildContext context,
  SettingsEntry entry,
  String basePath, {
  required bool replace,
}) {
  if (entry.page == null) return entry.onTap?.call(context);
  final path = '$basePath/${entry.id}';
  replace ? context.replace(path) : context.push(path);
}

/// A phone page: the way back, the title large, then its content.
class _Page extends StatelessWidget {
  const _Page({
    required this.back,
    required this.title,
    required this.children,
  });

  final (String, String) back;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final (label, fallback) = back;
    return Scaffold(
      body: SafeArea(
        child: SettingsList(
          children: [
            _Back(label: label, fallback: fallback),
            _Title(title),
            const SizedBox(height: AppSpacing.xl),
            // No gap between them: each group already leaves its own below.
            ...children,
          ],
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(text, style: Theme.of(context).textTheme.displaySmall),
  );
}

/// «‹ Mis eventos»: back where the page came from, else to [fallback].
class _Back extends StatelessWidget {
  const _Back({required this.label, required this.fallback});

  final String label;
  final String fallback;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      ),
      icon: const Icon(Icons.chevron_left),
      label: Text(label),
      onPressed: () => UpButton.go(context, fallback),
    ),
  );
}

/// A group's rows in one white box, each with what it holds and a chevron.
class _Rows extends StatelessWidget {
  const _Rows({required this.entries, required this.basePath});

  final List<SettingsEntry> entries;
  final String basePath;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SettingsBox(
      children: [
        for (final entry in entries)
          ListTile(
            title: Text(
              entry.title,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: entry.danger ? scheme.error : null,
              ),
            ),
            subtitle: entry.subtitle == null ? null : Text(entry.subtitle!),
            trailing: Icon(
              Icons.chevron_right,
              color: entry.danger ? scheme.error : null,
            ),
            onTap: () => _open(context, entry, basePath, replace: false),
          ),
      ],
    );
  }
}
