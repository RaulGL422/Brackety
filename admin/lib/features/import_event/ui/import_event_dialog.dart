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
import 'import_summary_view.dart';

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
    // Full screen on a phone: the buttons stay at the bottom.
    final compact = WindowSize.of(context) == WindowSize.compact;
    return Column(
      mainAxisSize: compact ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(l10n),
        Flexible(
          fit: compact ? FlexFit.tight : FlexFit.loose,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.s,
              AppSpacing.xl,
              AppSpacing.l,
            ),
            child: _created == null
                ? _form(l10n)
                : ImportDone(
                    email: _account!.email,
                    name: _name.text.trim(),
                    date: _date!,
                    created: _created!,
                    onAgain: _again,
                  ),
          ),
        ),
        if (_created == null)
          ImportFooter(
            // The account is only named once everything is ready.
            email: _ready ? _account!.email : null,
            creating: _creating,
            onCreate: _create,
          ),
      ],
    );
  }

  Widget _header(AppLocalizations l10n) => Padding(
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
            widget.account == null ? l10n.importTitle : l10n.importGiveTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        IconButton(
          tooltip: l10n.importClose,
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    ),
  );

  Widget _form(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.l,
    children: [
      Text(l10n.importIntro),
      ..._fileField(l10n),
      ..._accountField(l10n),
      _nameAndDate(l10n),
      if (_createError case final error?) ImportAlert(error),
    ],
  );

  List<Widget> _fileField(AppLocalizations l10n) => [
    Text(l10n.importFile, style: Theme.of(context).textTheme.titleSmall),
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
    if (_fileError case final error?) ImportAlert(error),
    if (_summary case final s?) ImportSummaryView(s),
  ];

  List<Widget> _accountField(AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    return [
      Text(l10n.importAccount, style: Theme.of(context).textTheme.titleSmall),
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
    ];
  }

  Widget _nameAndDate(AppLocalizations l10n) {
    final compact = WindowSize.of(context) == WindowSize.compact;
    final date = _date;
    return Flex(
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
    );
  }
}
