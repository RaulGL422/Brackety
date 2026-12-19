import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/gen/app_localizations.dart';
import 'documents.dart';
import 'documents_ui.dart' show openDocument;
import 'rulebook.dart';
import 'rulebook_ui.dart' show openRulebook;

/// The mat manager's «Documentos» (Raul, 2026-12-10, 2026-12-19): the rulebook of the test played
/// now on [currentTest] first, the other tests' and the general one, then the [docs] of interest.
/// With one rulebook and no documents it opens at once.
Future<void> openRulebooks(
  BuildContext context,
  WidgetRef ref,
  String eventId, {
  String? currentTest,
  List<EventDocument> docs = const [],
}) async {
  var tests = <TestRulebook>[];
  try {
    tests = await ref.read(testRulebooksProvider(eventId).future);
  } catch (_) {
    if (docs.isEmpty && context.mounted) openRulebook(context, ref, eventId);
    if (docs.isEmpty) return;
  }
  if (!context.mounted) return;
  if (tests.isEmpty && docs.isEmpty) return openRulebook(context, ref, eventId);
  final general =
      tests.isEmpty || ref.read(rulebookPdfProvider(eventId)).value != null;
  final ordered = [
    ...tests.where((t) => t.testName == currentTest),
    ...tests.where((t) => t.testName != currentTest),
  ];
  final l10n = AppLocalizations.of(context);
  final picked = await showModalBottomSheet<Object>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
            child: Text(
              docs.isEmpty ? l10n.eventTabRulebook : l10n.eventTabDocuments,
              style: Theme.of(sheet).textTheme.titleLarge,
            ),
          ),
          if (docs.isNotEmpty) _SheetHeading(l10n.documentsRulebooks),
          for (final t in ordered)
            ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(
                t.testName,
                style: t.testName == currentTest
                    ? const TextStyle(fontWeight: FontWeight.w700)
                    : null,
              ),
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
              onTap: () => Navigator.of(sheet).pop(true),
            ),
          if (docs.isNotEmpty) _SheetHeading(l10n.documentsTitle),
          for (final d in docs)
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(d.name),
              subtitle: d.description.isEmpty ? null : Text(d.description),
              onTap: () => Navigator.of(sheet).pop(d),
            ),
        ],
      ),
    ),
  );
  if (!context.mounted) return;
  switch (picked) {
    case EventDocument():
      openDocument(context, ref, eventId, picked);
    case String():
      openRulebook(
        context,
        ref,
        eventId,
        testId: picked,
        title: tests.firstWhere((t) => t.testId == picked).testName,
      );
    case true:
      openRulebook(context, ref, eventId, title: l10n.rulebookGeneral);
  }
}

class _SheetHeading extends StatelessWidget {
  const _SheetHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.l,
      AppSpacing.m,
      AppSpacing.l,
      AppSpacing.xs,
    ),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}
