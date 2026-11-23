import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class CustomerSiteDetailsScreen extends StatelessWidget {
  const CustomerSiteDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Plant Details', subtitle: 'Jamshedpur Plant B'),
      body: SingleChildScrollView(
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Jamshedpur Plant B', style: TextStyles.titleLg),
                      const StatusBadge(label: 'Operational', type: BadgeType.success),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Sector 3 Industrial Estate, Jamshedpur, Jharkhand', style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
                  const SizedBox(height: 14),
                  const Divider(height: 1),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(Icons.precision_manufacturing, size: 18, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Text('14 Registered Production Units', style: TextStyles.bodyMd),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'View Installed Equipment',
              icon: Icons.precision_manufacturing,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.customerEquipment),
            ),
          ],
        ),
      ),
    );
  }
}
