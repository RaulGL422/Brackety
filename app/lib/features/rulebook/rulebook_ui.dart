import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/error_codes.dart';
import '../../l10n/gen/app_localizations.dart';
import 'rulebook.dart';
import 'rulebook_viewer.dart';

/// The rulebook of [test] when it has its own; else the list, with [test] first.
void openTestRulebook(
  BuildContext context,
  WidgetRef ref,
  String eventId,
  String? test,
) {
  final own = ref
      .read(testRulebooksProvider(eventId))
      .value
      ?.where((t) => t.testName == test)
      .firstOrNull;
  if (own == null) {
    openRulebooks(context, ref, eventId, currentTest: test);
  } else {
    openRulebook(
      context,
      ref,
      eventId,
      testId: own.testId,
      title: own.testName,
    );
  }
}

/// False only once known that neither the event nor any test has a rulebook.
/// A PDF uploaded, replaced or removed on another device meanwhile is loaded again.
bool hasRulebooks(WidgetRef ref, String eventId) {
  ref.listen(rulebookInfoProvider(eventId), (before, now) {
    if (before != null &&
        before.hasValue &&
        now.hasValue &&
        before.value != now.value) {
      ref.invalidate(rulebookPdfProvider(eventId));
    }
  });
  ref.listen(testRulebooksProvider(eventId), (before, now) {
    if (before == null || !before.hasValue || !now.hasValue) return;
    final old = {for (final t in before.value!) t.testId: t};
    for (final t in now.value!) {
      if (old[t.testId] != t) {
        ref.invalidate(
          testRulebookPdfProvider((eventId: eventId, testId: t.testId)),
        );
      }
    }
  });
  final general = ref.watch(rulebookPdfProvider(eventId));
  final tests = ref.watch(testRulebooksProvider(eventId));
  final noGeneral = general is AsyncData && general.value == null;
  return !noGeneral || (tests.value?.isNotEmpty ?? false);
}

/// The mat manager's «Reglamento» (Raul, 2026-12-10): with no test of its own, the event's PDF
/// at once; else a list with the test played now on [currentTest] first, the other tests and the
/// general one.
Future<void> openRulebooks(
  BuildContext context,
  WidgetRef ref,
  String eventId, {
  String? currentTest,
}) async {
  final List<TestRulebook> tests;
  try {
    tests = await ref.read(testRulebooksProvider(eventId).future);
  } catch (_) {
    if (context.mounted) openRulebook(context, ref, eventId);
    return;
  }
  if (!context.mounted) return;
  if (tests.isEmpty) return openRulebook(context, ref, eventId);
  final general = ref.read(rulebookPdfProvider(eventId)).value != null;
  final ordered = [
    ...tests.where((t) => t.testName == currentTest),
    ...tests.where((t) => t.testName != currentTest),
  ];
  final l10n = AppLocalizations.of(context);
  final picked = await showModalBottomSheet<String?>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
            child: Text(
              l10n.eventTabRulebook,
              style: Theme.of(sheet).textTheme.titleLarge,
            ),
          ),
          for (final t in ordered)
            ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(t.testName),
              subtitle: Text(
                t.testName == currentTest
                    ? '${l10n.rulebookNow} · ${t.fileName}'
                    : t.fileName,
              ),
              onTap: () => Navigator.of(sheet).pop(t.testId),
            ),
          if (general)
            ListTile(
              leading: const Icon(Icons.library_books_outlined),
              title: Text(l10n.rulebookGeneral),
              subtitle: Text(l10n.rulebookGeneralHint),
              onTap: () => Navigator.of(sheet).pop(''),
            ),
        ],
      ),
    ),
  );
  if (picked == null || !context.mounted) return;
  openRulebook(
    context,
    ref,
    eventId,
    testId: picked.isEmpty ? null : picked,
    title: picked.isEmpty
        ? l10n.rulebookGeneral
        : tests.firstWhere((t) => t.testId == picked).testName,
  );
}

/// The event's rulebook or, with [testId], that test's own, in the app's viewer.
void openRulebook(
  BuildContext context,
  WidgetRef ref,
  String eventId, {
  String? testId,
  String? title,
}) {
  final provider = testId == null
      ? rulebookPdfProvider(eventId)
      : testRulebookPdfProvider((eventId: eventId, testId: testId));
  // A failed load (no network when the screen opened) is tried again.
  if (ref.read(provider).hasError) ref.invalidate(provider);
  showRulebook(context, (
    title: title ?? AppLocalizations.of(context).eventTabRulebook,
    pdf: provider,
    key: testId == null ? eventId : '$eventId/$testId',
  ));
}

/// In the club's settings, under the page's title: upload, see, replace or remove the rulebook.
class RulebookSection extends ConsumerStatefulWidget {
  const RulebookSection({
    super.key,
    required this.eventId,
    this.testId,
    this.sport,
    this.label,
    this.row = false,
  });

  final String eventId;

  /// A row for a card of Ajustes (icon, [label] and the file, actions), with no heading or hint.
  final bool row;
  final String? label;

  /// The event's sport, for the heading.
  final String? sport;

  /// A test's own rulebook instead of the event's.
  final String? testId;

  @override
  ConsumerState<RulebookSection> createState() => _RulebookSectionState();
}

class _RulebookSectionState extends ConsumerState<RulebookSection> {
  var _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final testId = widget.testId;
    final name = testId == null
        ? ref
              .watch(rulebookInfoProvider(widget.eventId))
              .whenData((file) => file?.fileName)
        : ref
              .watch(testRulebooksProvider(widget.eventId))
              .whenData(
                (all) =>
                    all.where((t) => t.testId == testId).firstOrNull?.fileName,
              );
    final current = name.value;
    if (widget.row) {
      return _row(l10n, text, current, loading: name.isLoading);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (testId == null)
          Semantics(
            header: true,
            child: Text(
              widget.sport == null
                  ? l10n.rulebookGeneral
                  : l10n.rulebookOfSport(widget.sport!),
              style: text.titleMedium,
            ),
          ),
        Text(
          testId == null ? l10n.rulebookHint : l10n.testRulebookHint,
          style: text.bodySmall,
        ),
        const SizedBox(height: AppSpacing.s),
        Text(
          name.isLoading ? '…' : (current ?? l10n.rulebookNone),
          style: text.bodyLarge,
        ),
        _actions(l10n, current),
      ],
    );
  }

  Widget _row(
    AppLocalizations l10n,
    TextTheme text,
    String? current, {
    required bool loading,
  }) {
    final none = widget.testId == null
        ? l10n.rulebookGeneralNone
        : l10n.rulebookNone;
    return Wrap(
      spacing: AppSpacing.m,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.m,
          children: [
            const Icon(Icons.picture_as_pdf_outlined),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 220),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.label case final label?)
                    Text(
                      label,
                      style: text.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  Text(
                    loading ? '…' : (current ?? none),
                    style: widget.label == null
                        ? text.bodyLarge?.copyWith(fontWeight: FontWeight.w700)
                        : text.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        _actions(l10n, current),
      ],
    );
  }

  Widget _actions(AppLocalizations l10n, String? current) {
    final short = widget.row;
    return Wrap(
      spacing: AppSpacing.s,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        TextButton.icon(
          icon: const Icon(Icons.upload_file_outlined),
          label: Text(
            current == null
                ? l10n.rulebookUpload
                : short
                ? l10n.rulebookChange
                : l10n.rulebookReplace,
          ),
          onPressed: _busy ? null : _upload,
        ),
        if (current != null) ...[
          if (short)
            IconButton(
              icon: const Icon(Icons.menu_book_outlined),
              tooltip: l10n.rulebookOpen,
              onPressed: () => openRulebook(
                context,
                ref,
                widget.eventId,
                testId: widget.testId,
              ),
            )
          else
            TextButton.icon(
              icon: const Icon(Icons.menu_book_outlined),
              label: Text(l10n.rulebookOpen),
              onPressed: () => openRulebook(
                context,
                ref,
                widget.eventId,
                testId: widget.testId,
              ),
            ),
          TextButton.icon(
            icon: const Icon(Icons.delete_outline),
            label: Text(l10n.rulebookRemove),
            onPressed: _busy ? null : _remove,
          ),
        ],
      ],
    );
  }

  Future<void> _upload() async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    final List<PickedFile> picked;
    try {
      picked = await ref.read(pickFilesProvider)(
        accept: 'application/pdf,.pdf',
        multiple: false,
      );
    } on UnsupportedError {
      toasts.show(l10n.fileUploadWebOnly, kind: ToastKind.error);
      return;
    }
    if (picked.isEmpty) return;
    await _run(
      () => ref
          .read(rulebookRepositoryProvider)
          .upload(
            widget.eventId,
            picked.single.name,
            picked.single.bytes,
            widget.testId,
          ),
      done: () => toasts.show(l10n.rulebookUploaded, kind: ToastKind.success),
      failed: (e) => toasts.show(
        e is DioException && e.response?.statusCode == 400
            ? errorMessage(l10n, e, l10n.rulebookUploadError)
            : l10n.rulebookUploadFailed,
        kind: ToastKind.error,
      ),
    );
  }

  Future<void> _remove() async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    await _run(
      () => ref
          .read(rulebookRepositoryProvider)
          .delete(widget.eventId, widget.testId),
      done: () {},
      failed: (_) =>
          toasts.show(l10n.rulebookRemoveError, kind: ToastKind.error),
    );
  }

  Future<void> _run(
    Future<void> Function() action, {
    required VoidCallback done,
    required void Function(Object error) failed,
  }) async {
    setState(() => _busy = true);
    try {
      await action();
      done();
    } catch (e) {
      failed(e);
    } finally {
      ref.invalidate(rulebookInfoProvider(widget.eventId));
      ref.invalidate(rulebookPdfProvider(widget.eventId));
      ref.invalidate(testRulebooksProvider(widget.eventId));
      if (widget.testId case final testId?) {
        ref.invalidate(
          testRulebookPdfProvider((eventId: widget.eventId, testId: testId)),
        );
      }
      if (mounted) setState(() => _busy = false);
    }
  }
}
