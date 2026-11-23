import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../theme/text_styles.dart';

class ErrorViewWidget extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const ErrorViewWidget({
    super.key,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: AppColors.errorContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.error_outline, size: 28, color: AppColors.error),
            ),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: TextStyles.titleLg.copyWith(color: AppColors.onSurface),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyles.bodyMd.copyWith(color: AppColors.outline),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Try Again'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
