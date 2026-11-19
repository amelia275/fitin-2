import 'package:flutter/widgets.dart';

import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';

/// Label seksi kapital: `COLOR`, `ITEM DETAILS`, `MOST WORN`.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.color, this.trailing});

  final String text;
  final Color? color;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final label = Text(
      text.toUpperCase(),
      style: AppType.sectionLabel.copyWith(color: color ?? AppColors.label1),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    if (trailing == null) return label;
    return Row(
      children: [
        Flexible(child: label),
        const SizedBox(width: 8),
        trailing!,
      ],
    );
  }
}
