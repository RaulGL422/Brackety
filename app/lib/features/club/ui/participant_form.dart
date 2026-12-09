import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/steps_bar.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/ui/widgets/acceptance_checkbox.dart';
import '../../events/data/club_repository.dart';
import '../../events/data/event_category.dart';
import '../../events/data/measure_rules.dart';
import '../../events/data/participant.dart';
import '../../events/data/sex.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import '../../events/ui/measure_fields.dart';
import '../../legal/ui/legal_links.dart';
import 'category_choice.dart';
import 'club_panel_screen.dart';
import 'organizations_editor.dart';

/// Age on [day], as the server counts it for categories.
int ageOn(DateTime birthDate, DateTime day) {
  final age = day.year - birthDate.year;
  final birthdayPassed =
      day.month > birthDate.month ||
      (day.month == birthDate.month && day.day >= birthDate.day);
  return birthdayPassed ? age : age - 1;
}

/// Adds a student, or edits [participant], in three steps: a dialog on wide screens, the whole screen on
/// phones. Editing opens on the first step with everything filled in. Closes itself once saved.
Future<void> showParticipantForm(
  BuildContext context,
  String eventId, {
  Participant? participant,
}) {
  final form = _ParticipantForm(eventId: eventId, participant: participant);
  if (MediaQuery.sizeOf(context).width >= 600) {
    return showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 680),
          child: form,
        ),
      ),
    );
  }
  return Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => form));
}

class _ParticipantForm extends ConsumerStatefulWidget {
  const _ParticipantForm({required this.eventId, this.participant});

  final String eventId;
  final Participant? participant;

  @override
  ConsumerState<_ParticipantForm> createState() => _ParticipantFormState();
}

class _ParticipantFormState extends ConsumerState<_ParticipantForm> {
  final _form = GlobalKey<FormState>();
  late final _firstName = TextEditingController(
    text: widget.participant?.firstName,
  );
  late final _lastName = TextEditingController(
    text: widget.participant?.lastName,
  );
  late final _height = TextEditingController(
    text: widget.participant?.heightCm?.toString(),
  );
  late final _weight = TextEditingController(
    text: widget.participant?.weightKg?.toString(),
  );
  late DateTime? _birthDate = widget.participant?.birthDate;
  late Sex? _sex = widget.participant?.sex;
  // Ticked once already: whoever entered them accepted it then.
  late bool _consent =
      widget.participant != null && !widget.participant!.needsGuardian;
  late String? _categoryId = widget.participant?.chosenCategoryId;
  late String? _organizationId = widget.participant?.organizationId;
  var _step = 0;
  var _birthDateMissing = false;
  var _saving = false;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  DateTime get _eventDate =>
      ref.read(myEventProvider(widget.eventId)).value?.date ?? DateTime.now();

  List<EventCategory> get _categories =>
      ref.watch(eventSettingsProvider(widget.eventId)).value?.categories ?? [];

  /// The category their age gives them on the event's day.
  EventCategory? _ageCategory() {
    final age = ageOn(_birthDate!, _eventDate);
    return _categories
        .where((c) => c.minAge <= age && age <= c.maxAge)
        .firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 600;
    final title = Text(
      widget.participant == null ? l10n.participantAdd : l10n.participantEdit,
    );
    final body = Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (wide)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.xl,
                0,
              ),
              child: DefaultTextStyle(
                style: Theme.of(context).textTheme.headlineSmall!,
                child: title,
              ),
            ),
          StepsBar(
            names: [
              l10n.entryStepPerson,
              l10n.entryStepCompetition,
              l10n.entryStepConfirm,
            ],
            current: _step,
            onBack: _saving ? null : (i) => setState(() => _step = i),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.l),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: switch (_step) {
                  0 => _person(l10n),
                  1 => _competition(l10n),
                  _ => _confirm(l10n),
                },
              ),
            ),
          ),
          _actions(l10n),
        ],
      ),
    );
    if (wide) return body;
    return Scaffold(
      appBar: AppBar(title: title),
      body: SafeArea(child: body),
    );
  }

  List<Widget> _person(AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    String? required(String? v) =>
        v == null || v.trim().isEmpty ? l10n.fieldRequired : null;
    return [
      TextFormField(
        controller: _firstName,
        decoration: InputDecoration(labelText: l10n.firstName),
        maxLength: 60,
        textCapitalization: TextCapitalization.words,
        validator: required,
      ),
      TextFormField(
        controller: _lastName,
        decoration: InputDecoration(labelText: l10n.lastName),
        maxLength: 80,
        textCapitalization: TextCapitalization.words,
        validator: required,
      ),
      const SizedBox(height: AppSpacing.s),
      InkWell(
        onTap: _pickBirthDate,
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: l10n.birthDate,
            errorText: _birthDateMissing ? l10n.fieldRequired : null,
            suffixIcon: const Icon(Icons.calendar_today_outlined),
          ),
          child: Text(
            _birthDate == null
                ? ''
                : DateFormat.yMd(locale).format(_birthDate!),
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.m),
      SexField(
        initialValue: _sex,
        requiredText: l10n.fieldRequired,
        onChanged: (sex) => _sex = sex,
      ),
    ];
  }

  List<Widget> _competition(AppLocalizations l10n) {
    final measures =
        ref.watch(myEventProvider(widget.eventId)).value?.measures ??
        const MeasureRules();
    final byAge = _ageCategory();
    return [
      OrganizationChoice(
        eventId: widget.eventId,
        value: _organizationId,
        onChanged: (id) => setState(() => _organizationId = id),
      ),
      if (measures.height != MeasureRequirement.off)
        HeightField(controller: _height),
      if (measures.weight != MeasureRequirement.off)
        WeightField(controller: _weight),
      const SizedBox(height: AppSpacing.s),
      CategoryChoice(
        eventId: widget.eventId,
        value: _categoryId,
        onChanged: (id) => setState(() => _categoryId = id),
      ),
      const SizedBox(height: AppSpacing.s),
      Text(
        byAge == null ? l10n.entryNoAgeCategory : l10n.entryByAge(byAge.name),
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ];
  }

  List<Widget> _confirm(AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final text = Theme.of(context).textTheme;
    final age = ageOn(_birthDate!, _eventDate);
    final category = _categoryId == null
        ? _ageCategory()
        : _categories.where((c) => c.id == _categoryId).firstOrNull;
    final height = int.tryParse(_height.text.trim());
    final weight = parseWeight(_weight.text);
    return [
      Text(
        '${_firstName.text.trim()} ${_lastName.text.trim()}',
        style: text.titleLarge,
      ),
      const SizedBox(height: AppSpacing.xs),
      Text(
        [
          l10n.participantAgeCategory(age, category?.name ?? l10n.noCategory),
          sexText(l10n, _sex),
          if (height != null) l10n.heightCm(height),
          if (weight != null) weightText(l10n, locale, weight),
        ].join(' · '),
        style: text.bodyMedium,
      ),
      const SizedBox(height: AppSpacing.l),
      AcceptanceCheckbox(
        boxed: true,
        initialValue: _consent,
        requiredText: l10n.entryConsentRequired,
        onChanged: (v) => _consent = v,
        title: PrivacyNotice(message: l10n.entryConsent),
      ),
    ];
  }

  Widget _actions(AppLocalizations l10n) {
    final last = _step == 2;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        0,
        AppSpacing.l,
        AppSpacing.l,
      ),
      child: Wrap(
        alignment: WrapAlignment.end,
        spacing: AppSpacing.s,
        runSpacing: AppSpacing.s,
        children: [
          TextButton(
            onPressed: _saving
                ? null
                : () => _step == 0
                      ? Navigator.pop(context)
                      : setState(() => _step--),
            child: Text(
              _step == 0
                  ? CoreLocalizations.of(context).cancel
                  : l10n.entryBack,
            ),
          ),
          FilledButton(
            onPressed: _saving ? null : (last ? _save : _next),
            child: Text(
              !last
                  ? l10n.entryNext
                  : widget.participant == null
                  ? l10n.entriesRegister
                  : CoreLocalizations.of(context).save,
            ),
          ),
        ],
      ),
    );
  }

  void _next() {
    final valid = _form.currentState!.validate();
    if (_step == 0) {
      setState(() => _birthDateMissing = _birthDate == null);
      if (!valid || _birthDate == null || _sex == null) return;
    } else if (!valid) {
      return;
    }
    setState(() => _step++);
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 10),
      firstDate: DateTime(now.year - 100),
      lastDate: now.subtract(const Duration(days: 1)),
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null) {
      setState(() {
        _birthDate = picked;
        _birthDateMissing = false;
      });
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(clubRepositoryProvider)
          .saveParticipant(
            widget.eventId,
            participantId: widget.participant?.id,
            firstName: _firstName.text.trim(),
            lastName: _lastName.text.trim(),
            birthDate: _birthDate!,
            sex: _sex!,
            heightCm: int.tryParse(_height.text.trim()),
            weightKg: parseWeight(_weight.text),
            // The box covers every guardian; the server asks for it of minors only.
            guardianConsent: _consent,
            categoryId: _categoryId,
            organizationId: _organizationId,
          );
      ref.invalidate(participantsProvider(widget.eventId));
      if (mounted) Navigator.pop(context);
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      Toasts.of(context).show(saveErrorMessage(l10n, e), kind: ToastKind.error);
    }
  }
}
