import 'dart:async';

import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/settings_style.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/club_repository.dart';
import '../../events/data/staff_member.dart';
import '../../events/state/club_providers.dart';
import 'club_panel_screen.dart';

/// The person behind one staff account; saved once the club stops typing, like the event's name.
class StaffNameField extends ConsumerStatefulWidget {
  const StaffNameField({
    super.key,
    required this.eventId,
    required this.member,
  });

  final String eventId;
  final StaffMember member;

  @override
  ConsumerState<StaffNameField> createState() => _StaffNameFieldState();
}

class _StaffNameFieldState extends ConsumerState<StaffNameField> {
  late final _name = TextEditingController(
    text: widget.member.personName ?? '',
  );
  late var _saved = widget.member.personName ?? '';
  Timer? _typing;

  @override
  void dispose() {
    _typing?.cancel();
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    _typing?.cancel();
    final name = _name.text.trim();
    if (name == _saved) return;
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    final savedText = CoreLocalizations.of(context).saved;
    try {
      await ref
          .read(clubRepositoryProvider)
          .saveStaffName(widget.eventId, widget.member.id, name);
      _saved = name;
      ref
        ..invalidate(matsOverviewProvider(widget.eventId))
        ..invalidate(eventSettingsProvider(widget.eventId));
      toasts.show(
        savedText,
        kind: ToastKind.success,
        duration: const Duration(seconds: 1),
      );
    } on DioException catch (e) {
      toasts.show(saveErrorMessage(l10n, e), kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LabeledField(
      label: l10n.personName,
      child: TextField(
        controller: _name,
        maxLength: 80,
        decoration: InputDecoration(
          hintText: l10n.staffNameHint,
          helperText: l10n.staffPageNameHelp,
          counterText: '',
        ),
        textCapitalization: TextCapitalization.words,
        onChanged: (_) {
          _typing?.cancel();
          _typing = Timer(const Duration(milliseconds: 800), _save);
        },
        onSubmitted: (_) => _save(),
      ),
    );
  }
}
