import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../import_event/data/import_event_api.dart';
import '../../import_event/ui/club_picker.dart';
import '../data/events_api.dart';
import 'event_state_tag.dart';

/// Corrects the event's name, date and owner. Null if cancelled.
Future<EventChange?> askEventChange(
  BuildContext context,
  AdminEventDetail event,
) => showDialog<EventChange>(
  context: context,
  builder: (_) => ChangeEventDialog(event: event),
);

class ChangeEventDialog extends StatefulWidget {
  const ChangeEventDialog({super.key, required this.event});

  final AdminEventDetail event;

  @override
  State<ChangeEventDialog> createState() => _ChangeEventDialogState();
}

class _ChangeEventDialogState extends State<ChangeEventDialog> {
  late final _name = TextEditingController(text: widget.event.name);
  final _reason = TextEditingController();
  late DateTime _date = widget.event.date;
  late ClubAccount? _owner = ClubAccount(
    id: widget.event.hold.ownerAccountId,
    email: widget.event.ownerEmail,
  );

  bool get _newOwner =>
      _owner != null && _owner!.id != widget.event.hold.ownerAccountId;

  bool get _changed =>
      _newOwner ||
      _name.text.trim() != widget.event.name ||
      !DateUtils.isSameDay(_date, widget.event.date);

  bool get _ready =>
      _changed &&
      _owner != null &&
      _name.text.trim().isNotEmpty &&
      _reason.text.trim().isNotEmpty;

  @override
  void dispose() {
    _name.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(_date.year - 3),
      lastDate: DateTime(_date.year + 3),
    );
    if (date != null) setState(() => _date = date);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      actionsOverflowDirection: VerticalDirection.up,
      actionsOverflowButtonSpacing: AppSpacing.s,
      title: Text(l10n.eventChange),
      content: SizedBox(
        width: AppSizes.formMaxWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.l,
          children: [
            TextField(
              controller: _name,
              maxLength: 120,
              decoration: InputDecoration(labelText: l10n.importName),
              onChanged: (_) => setState(() {}),
            ),
            _dateField(l10n),
            ClubPicker(
              label: l10n.eventColumnOwner,
              account: _owner,
              onChanged: (account) => setState(() => _owner = account),
            ),
            if (_newOwner) _ownerNotice(l10n),
            TextField(
              controller: _reason,
              maxLength: 300,
              decoration: InputDecoration(
                labelText: l10n.reasonLabel,
                helperText: l10n.reasonHelper,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(CoreLocalizations.of(context).cancel),
        ),
        FilledButton(
          onPressed: _ready ? _save : null,
          child: Text(l10n.eventChangeSave),
        ),
      ],
    );
  }

  Widget _ownerNotice(AppLocalizations l10n) {
    final hold = widget.event.hold;
    return EventNotice(
      icon: Icons.warning_amber,
      color: BracketyColors.of(context).warning,
      title: hold.league == null
          ? l10n.eventOwnerChange
          : l10n.eventOwnerChangeLeague,
      body: hold.league == null
          ? l10n.eventOwnerChangeBody(widget.event.ownerEmail)
          : l10n.eventOwnerChangeLeagueBody(
              hold.league!,
              _owner!.email,
              widget.event.ownerEmail,
            ),
    );
  }

  Widget _dateField(AppLocalizations l10n) {
    final locked = widget.event.hold.dateLocked;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        Text(
          l10n.eventColumnDate,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(AppSizes.touchTarget),
            alignment: AlignmentDirectional.centerStart,
          ),
          icon: const Icon(Icons.event),
          label: Text(l10n.eventDate(_date)),
          onPressed: locked ? null : _pickDate,
        ),
        if (locked)
          Text(
            l10n.eventDateLocked,
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }

  void _save() => Navigator.pop(context, (
    name: _name.text.trim(),
    date: _date,
    ownerAccountId: _owner!.id,
    reason: _reason.text.trim(),
  ));
}
