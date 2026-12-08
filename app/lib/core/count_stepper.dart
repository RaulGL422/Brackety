import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

/// "label  [−] value [+]": one tap per change, no keyboard. The buttons stop at [min] and [max].
/// Square buttons a thumb finds without looking, and the value large, as on the scoreboard.
class CountStepper extends StatelessWidget {
  const CountStepper({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.lessTooltip,
    required this.moreTooltip,
    required this.onChanged,
    this.leading,
    this.hint,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final String lessTooltip;
  final String moreTooltip;
  final ValueChanged<int> onChanged;

  /// Before the label, such as the medal's disc.
  final Widget? leading;

  /// A line under the label.
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final square = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.s),
    );
    Widget button(String tooltip, IconData icon, VoidCallback? onPressed) =>
        IconButton.filledTonal(
          tooltip: tooltip,
          icon: Icon(icon),
          style: IconButton.styleFrom(
            shape: square,
            minimumSize: const Size.square(AppSizes.touchTarget),
          ),
          onPressed: onPressed,
        );
    final title = Expanded(
      child: hint == null
          ? Text(label, style: text.bodyLarge)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(hint!, style: text.bodySmall),
              ],
            ),
    );
    final buttons = [
      button(
        lessTooltip,
        Icons.remove,
        value > min ? () => onChanged(value - 1) : null,
      ),
      SizedBox(
        width: 40,
        child: Text(
          '$value',
          textAlign: TextAlign.center,
          style: text.headlineSmall,
          semanticsLabel: '$label $value',
        ),
      ),
      button(
        moreTooltip,
        Icons.add,
        value < max ? () => onChanged(value + 1) : null,
      ),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      // Too narrow for the label beside the buttons: the buttons go under it.
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth >= 340
            ? Row(
                spacing: AppSpacing.s,
                children: [?leading, title, ...buttons],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.xs,
                children: [
                  Row(spacing: AppSpacing.s, children: [?leading, title]),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: AppSpacing.s,
                    children: buttons,
                  ),
                ],
              ),
      ),
    );
  }
}
