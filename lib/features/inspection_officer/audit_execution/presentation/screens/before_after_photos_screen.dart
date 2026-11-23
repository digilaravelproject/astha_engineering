import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';

class BeforeAfterPhotosScreen extends StatelessWidget {
  const BeforeAfterPhotosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Before & After Maintenance Comparison'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          children: [
            _buildComparisonCard(
              title: 'Primary Air Intake Filter Element',
              beforeNote: 'Heavy soot accumulation, restricted airflow (10:14 AM)',
              afterNote: 'Clean OEM micro-filter installed, 100% flow restored (11:02 AM)',
            ),
            const SizedBox(height: 16),
            _buildComparisonCard(
              title: 'Coupling Flange Seal Replacement',
              beforeNote: 'Oil seepage visible around flange perimeter',
              afterNote: 'Re-torqued with new Nitrile O-ring gasket, zero leak observed',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonCard({
    required String title,
    required String beforeNote,
    required String afterNote,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyles.titleMd),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 110,
                  decoration: BoxDecoration(
                    color: AppColors.errorContainer.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.history_toggle_off, color: AppColors.error),
                      const SizedBox(height: 4),
                      Text('BEFORE', style: TextStyles.labelSm.copyWith(color: AppColors.error, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 110,
                  decoration: BoxDecoration(
                    color: AppColors.successContainer.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.task_alt, color: AppColors.success),
                      const SizedBox(height: 4),
                      Text('AFTER', style: TextStyles.labelSm.copyWith(color: AppColors.success, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text('• Before: $beforeNote', style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
          const SizedBox(height: 2),
          Text('• After: $afterNote', style: TextStyles.bodySm.copyWith(color: AppColors.success)),
        ],
      ),
    );
  }
}
