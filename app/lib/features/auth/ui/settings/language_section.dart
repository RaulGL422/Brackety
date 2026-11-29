import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/gen/app_localizations.dart';
import '../../state/account_controller.dart';
import 'settings_section.dart';

class LanguageSection extends ConsumerWidget {
  const LanguageSection({super.key, required this.locale});

  final String locale;

  Future<void> _select(BuildContext context, WidgetRef ref, String code) async {
    final toasts = Toasts.of(context);
    final error = AppLocalizations.of(context).settingsLanguageError;
    try {
      await ref.read(accountProvider.notifier).setLocale(code);
    } on DioException {
      toasts.show(error, kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SettingsGroup(
      title: l10n.settingsLanguage,
      children: [
        RadioGroup<String>(
          groupValue: locale,
          onChanged: (code) => _select(context, ref, code!),
          child: SettingsBox(
            children: [
              for (final (code, name) in [
                ('es', l10n.languageSpanish),
                ('en', l10n.languageEnglish),
              ])
                RadioListTile<String>(
                  value: code,
                  title: Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
        ),
        SettingsNote(l10n.settingsLanguageHint),
      ],
    );
  }
}
