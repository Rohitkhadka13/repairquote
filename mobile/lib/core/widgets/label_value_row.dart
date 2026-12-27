import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_spacing.dart';

/// A labelled value row that adapts to large accessibility text sizes.
///
/// At normal text sizes the label occupies a fixed-width column so values line
/// up. At large text sizes the label sits above the value so long labels never
/// split mid-word and values keep the full card width.
class LabelValueRow extends StatelessWidget {
  const LabelValueRow({
    super.key,
    required this.label,
    required this.value,
    this.labelWidth = 112,
    this.valueKey,
  });

  final String label;
  final String value;
  final double labelWidth;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final textScaler = MediaQuery.textScalerOf(context);
    final isLargeText = textScaler.scale(14) / 14 > 1.3;
    final labelStyle = textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final valueStyle = textTheme.bodyMedium;

    if (isLargeText) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: labelStyle),
          const SizedBox(height: AppSpacing.xs),
          Text(value, key: valueKey, style: valueStyle),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: labelWidth,
          child: Text(label, style: labelStyle),
        ),
        Expanded(
          child: Text(value, key: valueKey, style: valueStyle),
        ),
      ],
    );
  }
}
