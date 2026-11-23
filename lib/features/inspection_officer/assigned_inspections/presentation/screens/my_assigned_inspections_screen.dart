import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class MyAssignedInspectionsScreen extends StatelessWidget {
  final bool isEmbedded;

  const MyAssignedInspectionsScreen({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: isEmbedded ? null : const CustomAppBar(title: 'My Assigned Inspections'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.pageMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isEmbedded) ...[
                Text('Assigned Inspection Schedule', style: TextStyles.headlineSm),
                const SizedBox(height: 12),
              ],
              _buildVisitCard(
                context,
                code: 'AE-INSP-892',
                equipment: 'Rotary Screw Compressor',
                site: 'Jamshedpur Plant B • Bay 2',
                customer: 'Tata Steel Systems',
                time: 'Today, 10:00 AM',
                status: 'Pending',
                isActionable: true,
              ),
              const SizedBox(height: 12),
              _buildVisitCard(
                context,
                code: 'AE-INSP-894',
                equipment: 'Centrifugal Slurry Pump',
                site: 'Jamshedpur Plant B • Utility Wing',
                customer: 'Tata Steel Systems',
                time: 'Today, 02:30 PM',
                status: 'Scheduled',
              ),
              const SizedBox(height: 12),
              _buildVisitCard(
                context,
                code: 'AE-INSP-901',
                equipment: 'Hydraulic Press 500T',
                site: 'Haridwar Turbine Shop',
                customer: 'BHEL',
                time: 'Tomorrow, 11:00 AM',
                status: 'Critical Alert',
                isCritical: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVisitCard(
    BuildContext context, {
    required String code,
    required String equipment,
    required String site,
    required String customer,
    required String time,
    required String status,
    bool isActionable = false,
    bool isCritical = false,
  }) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, AppRoutes.officerInspectionDetails),
      borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
          border: Border.all(
            color: isCritical ? AppColors.error : AppColors.outlineVariant,
            width: isCritical ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(code, style: TextStyles.monoSm.copyWith(fontWeight: FontWeight.bold)),
                StatusBadge(
                  label: status,
                  type: isCritical ? BadgeType.error : (isActionable ? BadgeType.warning : BadgeType.info),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(equipment, style: TextStyles.titleLg),
            const SizedBox(height: 4),
            Text('$customer • $site', style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 16, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text(time, style: TextStyles.bodySm.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600)),
                  ],
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.officerStartInspection),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    minimumSize: const Size(80, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusSm)),
                  ),
                  child: Text('Start', style: TextStyles.labelSm.copyWith(color: AppColors.onPrimary)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
