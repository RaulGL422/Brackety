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

  Widget _button(String tooltip, IconData icon, VoidCallback? onPressed) =>
      IconButton.filledTonal(
        tooltip: tooltip,
        icon: Icon(icon),
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.s),
          ),
          minimumSize: const Size.square(AppSizes.touchTarget),
        ),
        onPressed: onPressed,
      );

  Widget _title(TextTheme text) => hint == null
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
        );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      // Too narrow for the label beside the buttons: the buttons go under it.
      child: OverflowBar(
        alignment: MainAxisAlignment.spaceBetween,
        overflowAlignment: OverflowBarAlignment.start,
        spacing: AppSpacing.s,
        overflowSpacing: AppSpacing.xs,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.s,
            children: [
              ?leading,
              Flexible(child: _title(text)),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.s,
            children: [
              _button(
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
              _button(
                moreTooltip,
                Icons.add,
                value < max ? () => onChanged(value + 1) : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
