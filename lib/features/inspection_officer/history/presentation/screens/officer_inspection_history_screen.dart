import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class OfficerInspectionHistoryScreen extends StatelessWidget {
  final bool isEmbedded;

  const OfficerInspectionHistoryScreen({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: isEmbedded ? null : const CustomAppBar(title: 'My Audit History'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.pageMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isEmbedded) ...[
                Text('Completed Field Inspections', style: TextStyles.headlineSm),
                const SizedBox(height: 12),
              ],
              _buildHistoryItem(
                context,
                code: 'AE-INSP-881',
                equipment: 'High-Pressure Steam Boiler',
                site: 'L&T Hazira Boiler Bay 4',
                date: '21 Nov 2026',
              ),
              const SizedBox(height: 12),
              _buildHistoryItem(
                context,
                code: 'AE-INSP-872',
                equipment: 'Air Separation Unit Cold Box',
                site: 'Tata Steel Pune Chakan Unit 2',
                date: '18 Nov 2026',
              ),
              const SizedBox(height: 12),
              _buildHistoryItem(
                context,
                code: 'AE-INSP-860',
                equipment: 'Centrifugal Slurry Pump',
                site: 'Jamshedpur Plant B',
                date: '12 Nov 2026',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryItem(
    BuildContext context, {
    required String code,
    required String equipment,
    required String site,
    required String date,
  }) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, AppRoutes.officerInspectionDetails),
      borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(code, style: TextStyles.monoSm.copyWith(fontWeight: FontWeight.bold)),
                const StatusBadge(label: 'Synced & Certified', type: BadgeType.success),
              ],
            ),
            const SizedBox(height: 6),
            Text(equipment, style: TextStyles.titleMd),
            const SizedBox(height: 2),
            Text(site, style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
            const SizedBox(height: 8),
            Text('Date of Audit: $date', style: TextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}
