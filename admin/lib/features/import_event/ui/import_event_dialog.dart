import 'dart:async';

import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/data/admin_api_error.dart';
import '../../auth/ui/admin_texts.dart';
import '../data/import_event_api.dart';

/// Gives a club a new event set up from a package, with nobody in it. With [account] the club is fixed
/// («Darle un evento» in its card). Returns the new event's id when the superadmin asks to see it.
Future<String?> showImportEvent(BuildContext context, {ClubAccount? account}) {
  final compact = WindowSize.of(context) == WindowSize.compact;
  return showDialog<String>(
    context: context,
    builder: (_) {
      final body = ImportEventForm(account: account);
      return compact
          ? Dialog.fullscreen(child: body)
          : Dialog(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: body,
              ),
            );
    },
  );
}

class ImportEventForm extends ConsumerStatefulWidget {
  const ImportEventForm({super.key, this.account});

  final ClubAccount? account;

  @override
  ConsumerState<ImportEventForm> createState() => _ImportEventFormState();
}

class _ImportEventFormState extends ConsumerState<ImportEventForm> {
  final _name = TextEditingController();
  final _search = TextEditingController();
  PickedFile? _file;
  ImportSummary? _summary;
  String? _fileError;
  bool _reading = false;
  ClubAccount? _account;
  List<ClubAccount> _matches = const [];
  Timer? _debounce;
  DateTime? _date;
  bool _creating = false;
  String? _createError;
  ImportSummary? _created;

  ImportEventApi get _api => ref.read(importEventApiProvider);

  @override
  void initState() {
    super.initState();
    _account = widget.account;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _name.dispose();
    _search.dispose();
    super.dispose();
  }

  bool get _ready =>
      _summary != null &&
      _account != null &&
      _name.text.trim().isNotEmpty &&
      _date != null;

  Future<void> _pick() async {
    final picked = await ref.read(pickFilesProvider)(
      accept: '.brackety,.zip',
      multiple: false,
    );
    if (picked.isEmpty || !mounted) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _file = picked.single;
      _summary = null;
      _fileError = null;
      _reading = true;
    });
    try {
      final summary = await _api.preview(picked.single.bytes);
      if (!mounted) return;
      setState(() => _summary = summary);
      if (_name.text.trim().isEmpty) _name.text = summary.name;
    } on DioException catch (e) {
      final error = AdminApiError.from(e);
      if (!mounted) return;
      setState(
        () => _fileError = error.status == 400
            ? l10n.importFileInvalid
            : actionErrorMessage(l10n, error),
      );
    } finally {
      if (mounted) setState(() => _reading = false);
    }
  }

  void _searchClubs(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      final found = query.trim().isEmpty
          ? <ClubAccount>[]
          : await _api.clubs(query.trim());
      if (mounted) setState(() => _matches = found);
    });
  }

  Future<void> _pickDate() async {
    final now = ref.read(clockProvider)();
    final date = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (date != null) setState(() => _date = date);
  }

  Future<void> _create() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _creating = true;
      _createError = null;
    });
    try {
      final created = await _api.create(
        _file!.bytes,
        accountId: _account!.id,
        name: _name.text.trim(),
        date: _date!,
      );
      if (mounted) {
        setState(() => _created = created);
      }
    } on DioException catch (e) {
      if (mounted) {
        setState(
          () => _createError = actionErrorMessage(l10n, AdminApiError.from(e)),
        );
      }
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  void _again() => setState(() {
    _file = null;
    _summary = null;
    _created = null;
    _date = null;
    _name.clear();
    _account = widget.account;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    // Full screen on a phone: the buttons stay at the bottom.
    final compact = WindowSize.of(context) == WindowSize.compact;
    return Column(
      mainAxisSize: compact ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.l,
            AppSpacing.s,
            0,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.account == null
                      ? l10n.importTitle
                      : l10n.importGiveTitle,
                  style: text.headlineSmall,
                ),
              ),
              IconButton(
                tooltip: l10n.importClose,
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
        Flexible(
          fit: compact ? FlexFit.tight : FlexFit.loose,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.s,
              AppSpacing.xl,
              AppSpacing.l,
            ),
            child: _created == null ? _form(l10n) : _done(l10n, _created!),
          ),
        ),
        if (_created == null) _footer(l10n),
      ],
    );
  }

  Widget _form(AppLocalizations l10n) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final compact = WindowSize.of(context) == WindowSize.compact;
    final date = _date;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.l,
      children: [
        Text(l10n.importIntro),
        Text(l10n.importFile, style: text.titleSmall),
        if (_file == null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.upload_file),
              label: Text(l10n.importChooseFile),
              onPressed: _pick,
            ),
          )
        else
          Row(
            spacing: AppSpacing.m,
            children: [
              const Icon(Icons.description_outlined),
              Expanded(child: Text(_file!.name)),
              if (_reading)
                const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              TextButton(
                onPressed: _reading ? null : _pick,
                child: Text(l10n.importChangeFile),
              ),
            ],
          ),
        if (_fileError case final error?) _alert(error),
        if (_summary case final s?) _summaryView(l10n, s, compact),
        Text(l10n.importAccount, style: text.titleSmall),
        if (_account case final account?)
          Row(
            spacing: AppSpacing.m,
            children: [
              const Icon(Icons.groups_outlined),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(account.email),
                    if (account.organization case final organization?)
                      Text(
                        organization,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
              if (widget.account == null)
                TextButton(
                  onPressed: () => setState(() => _account = null),
                  child: Text(l10n.importChangeAccount),
                ),
            ],
          )
        else ...[
          TextField(
            controller: _search,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: l10n.importSearchHint,
              helperText: l10n.importOnlyClubs,
            ),
            onChanged: _searchClubs,
          ),
          for (final club in _matches.take(5))
            ListTile(
              title: Text(club.email),
              subtitle: club.organization == null
                  ? null
                  : Text(club.organization!),
              onTap: () => setState(() {
                _account = club;
                _matches = const [];
                _search.clear();
              }),
            ),
          if (_search.text.trim().isNotEmpty && _matches.isEmpty)
            Text(
              l10n.importNoClubs,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
        ],
        Flex(
          direction: compact ? Axis.vertical : Axis.horizontal,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.m,
          children: [
            Flexible(
              flex: compact ? 0 : 2,
              child: TextField(
                controller: _name,
                maxLength: 120,
                decoration: InputDecoration(labelText: l10n.importName),
                onChanged: (_) => setState(() {}),
              ),
            ),
            Flexible(
              flex: compact ? 0 : 1,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                icon: const Icon(Icons.event),
                label: Text(
                  date == null ? l10n.importChooseDate : l10n.importDate(date),
                ),
                onPressed: _pickDate,
              ),
            ),
          ],
        ),
        if (_createError case final error?) _alert(error),
      ],
    );
  }

  Widget _summaryView(AppLocalizations l10n, ImportSummary s, bool compact) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    Widget box(String title, List<String> lines, {required bool filled}) =>
        Container(
          padding: const EdgeInsets.all(AppSpacing.l),
          decoration: BoxDecoration(
            color: filled ? scheme.surfaceContainer : null,
            border: filled ? null : Border.all(color: scheme.outlineVariant),
            borderRadius: BorderRadius.circular(AppRadius.m),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Text(title, style: text.titleSmall),
              for (final line in lines) Text(line),
            ],
          ),
        );
    final comes = box(l10n.importComes, [
      l10n.importCategories(s.categories.length, s.categories.join(', ')),
      l10n.importTests(s.tests, s.testRulebooks),
      l10n.importMats(s.mats),
      l10n.importRules,
      if (s.rulebook) l10n.importRulebook,
    ], filled: true);
    final stays = box(l10n.importStays, [
      l10n.importParticipants(s.participants),
      l10n.importStaff(s.staff),
      l10n.importClubs(s.organizations),
      if (s.results) l10n.importResults,
      if (!s.rulebook) l10n.importRulebookMissing,
    ], filled: false);
    return compact
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.m,
            children: [comes, stays],
          )
        : IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.m,
              children: [
                Expanded(child: comes),
                Expanded(child: stays),
              ],
            ),
          );
  }

  Widget _alert(String message) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(AppRadius.m),
        ),
        child: Text(message, style: TextStyle(color: scheme.onErrorContainer)),
      ),
    );
  }

  Widget _footer(AppLocalizations l10n) {
    final account = _account;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.l,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s,
        children: [
          if (!_ready) Text(l10n.importMissing),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.m,
            runSpacing: AppSpacing.s,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.importCancel),
              ),
              FilledButton.icon(
                icon: _creating
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add),
                label: Text(
                  _creating
                      ? l10n.importCreating
                      : _ready
                      ? l10n.importCreateFor(account!.email)
                      : l10n.importCreate,
                ),
                onPressed: _ready && !_creating ? _create : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _done(AppLocalizations l10n, ImportSummary created) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.l,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.m,
          children: [
            const Icon(Icons.check_circle_outline, size: 28),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs,
                children: [
                  Text(
                    l10n.importDone(_account!.email),
                    style: text.titleMedium,
                  ),
                  Text(l10n.importDoneDetail(_name.text.trim(), _date!)),
                ],
              ),
            ),
          ],
        ),
        if (!created.rulebook) Text(l10n.importDoneRulebook),
        Wrap(
          spacing: AppSpacing.m,
          runSpacing: AppSpacing.s,
          children: [
            FilledButton(
              onPressed: () => Navigator.pop(context, created.eventId),
              child: Text(l10n.importSeeEvent),
            ),
            OutlinedButton(onPressed: _again, child: Text(l10n.importAnother)),
          ],
        ),
      ],
    );
  }
}
