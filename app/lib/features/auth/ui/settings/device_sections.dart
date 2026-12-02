import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/gen/app_localizations.dart';
import '../../../appearance/data/device_prefs.dart';
import '../../../appearance/state/device_prefs_provider.dart';
import 'settings_section.dart';

/// «150 %»: one of Brackety's own text sizes.
String textSizeLabel(AppLocalizations l10n, double scale) =>
    l10n.prefsTextSizePercent((scale * 100).round());

/// What this device prefers, saved on it alone (Raul, 2026-11-26).
void _change(WidgetRef ref, DevicePrefs Function(DevicePrefs) update) =>
    ref.read(devicePrefsProvider.notifier).change(update);

/// The size of the text, the device's or one of Brackety's own, and «Más contraste»
/// (Raul's canvas, 2026-11-26).
class TextContrastSection extends ConsumerWidget {
  const TextContrastSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final prefs = ref.watch(devicePrefsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SizeGroup(scale: prefs.textScale),
        SettingsGroup(
          title: l10n.prefsContrast,
          children: [
            SettingsBox(
              children: [
                SwitchListTile(
                  title: Text(
                    l10n.prefsMoreContrast,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(l10n.prefsMoreContrastHint),
                  value: prefs.moreContrast,
                  onChanged: (on) =>
                      _change(ref, (p) => p.copyWith(moreContrast: on)),
                ),
              ],
            ),
            SettingsNote(l10n.prefsContrastNote),
          ],
        ),
      ],
    );
  }
}

/// «Como en el dispositivo» or «Elegirlo aquí», and then the four sizes.
class _SizeGroup extends ConsumerWidget {
  const _SizeGroup({required this.scale});

  /// Brackety's own size; null follows the device.
  final double? scale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SettingsGroup(
      title: l10n.prefsTextSize,
      children: [
        RadioGroup<bool>(
          groupValue: scale != null,
          onChanged: (choose) => _change(
            ref,
            (p) => p.withTextScale(choose! ? _closestToDevice(context) : null),
          ),
          child: SettingsBox(
            children: [
              _Option(
                value: false,
                title: l10n.prefsTextDevice,
                hint: l10n.prefsTextDeviceHint,
              ),
              // The sizes belong to «Elegirlo aquí»: no line between them.
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Option(
                    value: true,
                    title: l10n.prefsTextOwn,
                    hint: l10n.prefsTextOwnHint,
                  ),
                  if (scale case final scale?) _OwnSize(scale: scale),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Choosing «Elegirlo aquí» starts at the size the device shows now, so nothing jumps.
  static double _closestToDevice(BuildContext context) {
    // Measured on body text: Android's nonlinear scaling grows tiny sizes differently.
    final now = MediaQuery.textScalerOf(context).scale(14) / 14;
    return DevicePrefs.textScales.reduce(
      (a, b) => (a - now).abs() <= (b - now).abs() ? a : b,
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.value, required this.title, required this.hint});

  final bool value;
  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) => RadioListTile<bool>(
    value: value,
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: Text(hint),
  );
}

/// The four sizes, each label drawn a little larger, and a sample of the text.
class _OwnSize extends ConsumerWidget {
  const _OwnSize({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        0,
        AppSpacing.l,
        AppSpacing.l,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Four labels at 200 % would not fit a phone: the picker grows by 30 % at most.
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: SegmentedButton<double>(
              segments: [
                for (final (i, option) in DevicePrefs.textScales.indexed)
                  ButtonSegment(
                    value: option,
                    // Shrinks rather than breaking «200 %» in two lines.
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        textSizeLabel(l10n, option),
                        style: TextStyle(fontSize: 14.0 + i),
                      ),
                    ),
                  ),
              ],
              selected: {scale},
              showSelectedIcon: false,
              onSelectionChanged: (selection) =>
                  _change(ref, (p) => p.withTextScale(selection.single)),
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          Container(
            padding: const EdgeInsets.all(AppSpacing.m),
            decoration: BoxDecoration(
              border: Border.all(color: theme.colorScheme.outline),
              borderRadius: BorderRadius.circular(AppRadius.m),
            ),
            child: Text(
              l10n.prefsTextPreview,
              style: theme.textTheme.titleMedium,
            ),
          ),
        ],
      ),
    );
  }
}

/// How many finished events «Mis eventos» lists.
class MyEventsPrefsSection extends ConsumerWidget {
  const MyEventsPrefsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final finished = ref.watch(devicePrefsProvider.select((p) => p.finished));
    return SettingsSection(
      children: [
        DropdownButtonFormField<FinishedShown>(
          initialValue: finished,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.prefsFinished),
          items: [
            for (final (value, label) in [
              (FinishedShown.latest, l10n.prefsFinishedLatest),
              (FinishedShown.all, l10n.prefsFinishedAll),
              (FinishedShown.none, l10n.prefsFinishedNone),
            ])
              DropdownMenuItem(value: value, child: Text(label)),
          ],
          onChanged: (value) =>
              _change(ref, (p) => p.copyWith(finished: value)),
        ),
      ],
    );
  }
}

/// The bell, the buzz and the screen while refereeing or keeping the table.
class ScoreboardPrefsSection extends ConsumerWidget {
  const ScoreboardPrefsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final prefs = ref.watch(devicePrefsProvider);
    Widget toggle(
      String title,
      String hint,
      bool value,
      DevicePrefs Function(DevicePrefs, bool) update,
    ) => SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(hint),
      value: value,
      onChanged: (on) => _change(ref, (p) => update(p, on)),
    );
    return SettingsSection(
      children: [
        Text(l10n.prefsScoreboardHint),
        const SizedBox(height: AppSpacing.s),
        toggle(
          l10n.prefsBell,
          l10n.prefsBellHint,
          prefs.bell,
          (p, on) => p.copyWith(bell: on),
        ),
        toggle(
          l10n.prefsVibrate,
          l10n.prefsVibrateHint,
          prefs.vibrate,
          (p, on) => p.copyWith(vibrate: on),
        ),
        toggle(
          l10n.prefsScreenOn,
          l10n.prefsScreenOnHint,
          prefs.keepScreenOn,
          (p, on) => p.copyWith(keepScreenOn: on),
        ),
      ],
    );
  }
}
