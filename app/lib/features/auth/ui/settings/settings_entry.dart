import 'package:flutter/widgets.dart';

/// One row of a settings index: it opens its own page, or does [onTap] (a license page, a link).
class SettingsEntry {
  const SettingsEntry({
    required this.id,
    required this.title,
    this.subtitle,
    this.page,
    this.onTap,
    this.danger = false,
    this.inline = false,
  });

  final String id;
  final String title;
  final String? subtitle;
  final WidgetBuilder? page;
  final void Function(BuildContext context)? onTap;
  final bool danger;

  /// True for a page the phone's index shows in place of its row (language and appearance).
  final bool inline;
}

class SettingsEntryGroup {
  const SettingsEntryGroup(this.title, this.entries);

  final String title;
  final List<SettingsEntry> entries;
}
