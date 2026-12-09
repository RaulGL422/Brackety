import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../data/import_csv.dart';

/// «Rellena la plantilla»: its columns with what goes in each, the template to download, and a text
/// to ask any AI to fill it from a PDF or a photo, warning about the personal data that leaves.
class TemplateStep extends StatelessWidget {
  const TemplateStep({
    super.key,
    required this.onDownload,
    required this.onNext,
  });

  final VoidCallback onDownload;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(AppSpacing.l),
    children: [
      _TemplateCard(onDownload: onDownload),
      const SizedBox(height: AppSpacing.l),
      const _AiCard(),
      const SizedBox(height: AppSpacing.l),
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, AppSizes.touchTarget),
          ),
          onPressed: onNext,
          child: Text(AppLocalizations.of(context).importTemplateDone),
        ),
      ),
    ],
  );
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.m,
        children: children,
      ),
    ),
  );
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({required this.onDownload});

  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return _StepCard(
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.m,
          runSpacing: AppSpacing.s,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.importTemplateTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, AppSizes.touchTarget),
              ),
              icon: const Icon(Icons.download_outlined),
              label: Text(l10n.importTemplate),
              onPressed: onDownload,
            ),
          ],
        ),
        Text(
          l10n.importTemplateBody,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const _ColumnsTable(),
      ],
    );
  }
}

class _ColumnsTable extends StatelessWidget {
  const _ColumnsTable();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final columns = [
      ('nombre', l10n.importColRequired, l10n.importColFirstNameExample),
      ('apellidos', l10n.importColRequired, l10n.importColLastNameExample),
      ('fecha_nacimiento', l10n.importColBirth, '14/03/2017'),
      ('sexo', l10n.importColSex, l10n.importColSexExample),
      ('estatura_cm', l10n.importColIfAsked, '134'),
      ('peso_kg', l10n.importColWeight, '32,5'),
      ('categoria', l10n.importColCategory, l10n.importColCategoryExample),
    ];
    final line = BoxDecoration(
      border: Border(
        bottom: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
    );
    final head = theme.textTheme.labelMedium?.copyWith(
      fontWeight: FontWeight.w700,
    );
    final bold = theme.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
    );
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Table(
      columnWidths: const {
        0: IntrinsicColumnWidth(),
        1: FlexColumnWidth(2),
        2: FlexColumnWidth(),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          decoration: line,
          children: [
            for (final h in [
              l10n.importColColumn,
              l10n.importColWhat,
              l10n.importColExample,
            ])
              _Cell(Text(h, style: head)),
          ],
        ),
        for (final (name, what, example) in columns)
          TableRow(
            decoration: line,
            children: [
              _Cell(Text(name, style: bold)),
              _Cell(Text(what)),
              _Cell(Text(example, style: muted)),
            ],
          ),
      ],
    );
  }
}

class _AiCard extends StatelessWidget {
  const _AiCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = BracketyColors.of(context);
    final prompt = l10n.importAiPrompt(importColumns.join(';'));
    return _StepCard(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.description_outlined),
          title: Semantics(
            header: true,
            child: Text(
              l10n.importAiTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          subtitle: Text(l10n.importAiBody),
        ),
        Container(
          padding: const EdgeInsets.all(AppSpacing.m),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppRadius.s),
          ),
          child: SelectableText(prompt, style: theme.textTheme.bodySmall),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, AppSizes.touchTarget),
            ),
            icon: const Icon(Icons.copy),
            label: Text(l10n.importAiCopy),
            onPressed: () async {
              final toasts = Toasts.of(context);
              await Clipboard.setData(ClipboardData(text: prompt));
              toasts.show(l10n.importAiCopied, kind: ToastKind.success);
            },
          ),
        ),
        ListTile(
          tileColor: colors.warningContainer,
          iconColor: colors.onWarningContainer,
          textColor: colors.onWarningContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.s),
          ),
          leading: const Icon(Icons.shield_outlined),
          title: Text(l10n.importAiPrivacy),
        ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s,
      vertical: AppSpacing.m,
    ),
    child: child,
  );
}
