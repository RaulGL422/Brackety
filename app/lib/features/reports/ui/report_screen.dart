import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../core/page_heading.dart';
import '../../../l10n/gen/app_localizations.dart';
import 'my_reports.dart';
import 'report_form.dart';

/// «Avisar de un problema»: the form and, beside or below it, how the account's reports are going.
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  // Turning the device moves the form to the other layout: what was written goes with it.
  final _form = GlobalKey();

  static const _formWidth = 560.0;
  static const _listWidth = 480.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = WindowSize.of(context) == WindowSize.expanded;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? AppSpacing.xxxl : AppSpacing.l,
            vertical: AppSpacing.l,
          ),
          child: Align(
            alignment: wide
                ? AlignmentDirectional.topStart
                : Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: wide
                    ? _formWidth + AppSpacing.xxxl + _listWidth
                    : _formWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PageBack(label: l10n.eventsTitle, fallback: '/'),
                  PageHeading(l10n.reportTitle),
                  const SizedBox(height: AppSpacing.l),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.xxxl,
                      children: [
                        Expanded(flex: 7, child: ReportForm(key: _form)),
                        const Expanded(flex: 6, child: MyReports()),
                      ],
                    )
                  else ...[
                    ReportForm(key: _form),
                    const SizedBox(height: AppSpacing.xl),
                    const MyReports(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
