import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/gen/app_localizations.dart';

/// The template's columns, as the server reads them: the header stays in Spanish in every language.
const templateHeader =
    'nombre;apellidos;fecha_nacimiento;sexo;estatura_cm;peso_kg;categoria';

/// The three steps of an import, as a line at the top: where the club is and what follows.
class ImportSteps extends StatelessWidget {
  const ImportSteps({
    super.key,
    required this.current,
    required this.onTemplate,
  });

  /// 0 template, 1 upload, 2 review.
  final int current;

  /// Back to the template from the upload; null where it cannot go back.
  final VoidCallback? onTemplate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final names = [
      l10n.importStepTemplate,
      l10n.importStepUpload,
      l10n.importStepReview,
    ];
    Widget step(int i, {required bool compact}) {
      final on = i == current;
      final dot = CircleAvatar(
        radius: 14,
        backgroundColor: on
            ? theme.colorScheme.primary
            : theme.colorScheme.surfaceContainerHighest,
        foregroundColor: on
            ? theme.colorScheme.onPrimary
            : theme.colorScheme.onSurfaceVariant,
        child: Text(
          '${i + 1}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      );
      final label = Text(
        names[i],
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: on ? FontWeight.w700 : FontWeight.w500,
          color: on ? null : theme.colorScheme.onSurfaceVariant,
        ),
      );
      final content = Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s,
        children: [dot, if (on || !compact) label],
      );
      return Semantics(
        selected: on,
        label: l10n.importStepOf(i + 1, names.length, names[i]),
        excludeSemantics: true,
        child: i == 0 && onTemplate != null && current == 1
            ? InkWell(
                onTap: onTemplate,
                borderRadius: BorderRadius.circular(AppRadius.s),
                child: content,
              )
            : content,
      );
    }

    // A narrow phone names only the step it is on; the others keep their number.
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        AppSpacing.l,
        AppSpacing.l,
        0,
      ),
      child: LayoutBuilder(
        builder: (context, box) => Row(
          children: [
            for (var i = 0; i < names.length; i++) ...[
              if (i > 0)
                const Expanded(
                  child: Divider(indent: AppSpacing.s, endIndent: AppSpacing.s),
                ),
              step(i, compact: box.maxWidth < 480),
            ],
          ],
        ),
      ),
    );
  }
}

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
    final prompt = l10n.importAiPrompt(templateHeader);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final bold = theme.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
    );
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.l),
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.m,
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
                Text(l10n.importTemplateBody, style: muted),
                Table(
                  columnWidths: const {
                    0: IntrinsicColumnWidth(),
                    1: FlexColumnWidth(2),
                    2: FlexColumnWidth(),
                  },
                  defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                  children: [
                    TableRow(
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ),
                      ),
                      children: [
                        for (final h in [
                          l10n.importColColumn,
                          l10n.importColWhat,
                          l10n.importColExample,
                        ])
                          _Cell(
                            Text(
                              h,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    for (final (name, what, example) in columns)
                      TableRow(
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: theme.colorScheme.outlineVariant,
                            ),
                          ),
                        ),
                        children: [
                          _Cell(Text(name, style: bold)),
                          _Cell(Text(what)),
                          _Cell(Text(example, style: muted)),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.l),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.m,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s,
                  children: [
                    const Icon(Icons.description_outlined),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              l10n.importAiTitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(l10n.importAiBody, style: muted),
                        ],
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.m),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadius.s),
                  ),
                  child: SelectableText(
                    prompt,
                    style: theme.textTheme.bodySmall,
                  ),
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
                Container(
                  padding: const EdgeInsets.all(AppSpacing.m),
                  decoration: BoxDecoration(
                    color: BracketyColors.of(context).warningContainer,
                    borderRadius: BorderRadius.circular(AppRadius.s),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.s,
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        color: BracketyColors.of(context).onWarningContainer,
                      ),
                      Expanded(
                        child: Text(
                          l10n.importAiPrivacy,
                          style: TextStyle(
                            color: BracketyColors.of(context)
                                .onWarningContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.l),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, AppSizes.touchTarget),
            ),
            onPressed: onNext,
            child: Text(l10n.importTemplateDone),
          ),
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
