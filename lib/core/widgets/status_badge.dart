import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../theme/text_styles.dart';

enum BadgeType { success, warning, error, info, neutral }

class StatusBadge extends StatelessWidget {
  final String label;
  final BadgeType type;
  final bool showDot;

  const StatusBadge({
    super.key,
    required this.label,
    this.type = BadgeType.neutral,
    this.showDot = true,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color fgColor;
    Color dotColor;

    switch (type) {
      case BadgeType.success:
        bgColor = AppColors.successContainer;
        fgColor = AppColors.onSuccessContainer;
        dotColor = AppColors.success;
        break;
      case BadgeType.warning:
        bgColor = AppColors.warningContainer;
        fgColor = AppColors.onWarningContainer;
        dotColor = AppColors.warning;
        break;
      case BadgeType.error:
        bgColor = AppColors.errorContainer;
        fgColor = AppColors.onErrorContainer;
        dotColor = AppColors.error;
        break;
      case BadgeType.info:
        bgColor = AppColors.secondaryContainer;
        fgColor = AppColors.onSecondaryContainer;
        dotColor = AppColors.secondary;
        break;
      case BadgeType.neutral:
        bgColor = AppColors.surfaceContainer;
        fgColor = AppColors.onSurfaceVariant;
        dotColor = AppColors.outline;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyles.labelSm.copyWith(
              color: fgColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
