import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';

class CriticalEquipmentScreen extends StatelessWidget {
  const CriticalEquipmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Critical Equipment Alerts'),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        children: [
          _buildCriticalCard(
            asset: 'Hydraulic Press 500T (AE-EQ-1045)',
            site: 'Haridwar Turbine Shop',
            issue: 'High pressure hydraulic oil leak observed. Urgent seal overhaul mandated.',
          ),
          const SizedBox(height: 12),
          _buildCriticalCard(
            asset: 'Centrifugal Slurry Pump (AE-EQ-1044)',
            site: 'Jamshedpur Plant B',
            issue: 'High vibration amplitude (5.8 mm/s RMS) exceeds safe operating limit.',
          ),
        ],
      ),
    );
  }

  Widget _buildCriticalCard({
    required String asset,
    required String site,
    required String issue,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.errorContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
        border: Border.all(color: AppColors.error),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(asset, style: TextStyles.titleMd.copyWith(color: AppColors.onErrorContainer))),
              const StatusBadge(label: 'CRITICAL', type: BadgeType.error),
            ],
          ),
          const SizedBox(height: 4),
          Text(site, style: TextStyles.bodySm.copyWith(color: AppColors.onErrorContainer)),
          const SizedBox(height: 8),
          Text(issue, style: TextStyles.bodyMd.copyWith(color: AppColors.onErrorContainer)),
        ],
      ),
    );
  }
}
