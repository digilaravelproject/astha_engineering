import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class StartInspectionConfirmationScreen extends StatelessWidget {
  const StartInspectionConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Start Inspection'),
      body: Padding(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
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
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.secondaryContainer,
                          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                        ),
                        child: const Icon(Icons.precision_manufacturing, color: AppColors.primary, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Rotary Screw Compressor', style: TextStyles.titleLg),
                            Text('AE-EQ-1042 • Tata Steel Jamshedpur', style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(Icons.gps_fixed, size: 16, color: AppColors.success),
                      const SizedBox(width: 8),
                      Text('GPS Geofence Verified: On-Site', style: TextStyles.bodySm.copyWith(color: AppColors.success, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.schedule, size: 16, color: AppColors.outline),
                      const SizedBox(width: 8),
                      Text('Start Timestamp: Today, 10:04 AM', style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              ),
              child: Text(
                'Safety protocol: Ensure lockout/tagout (LOTO) is in effect before opening physical compressor panels.',
                style: TextStyles.bodySm.copyWith(color: AppColors.onSurfaceVariant),
              ),
            ),
            const Spacer(),
            CustomButton(
              text: 'Confirm & Begin Checklist',
              icon: Icons.checklist,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.officerChecklist),
            ),
          ],
        ),
      ),
    );
  }
}
