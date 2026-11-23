import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class CustomerEquipmentListScreen extends StatelessWidget {
  final bool isEmbedded;

  const CustomerEquipmentListScreen({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: isEmbedded ? null : const CustomAppBar(title: 'My Equipment Inventory'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.pageMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isEmbedded) ...[
                Text('Registered Industrial Assets', style: TextStyles.headlineSm),
                const SizedBox(height: 12),
              ],
              _buildEquipmentItem(
                context,
                name: 'Rotary Screw Compressor 110kW',
                code: 'AE-EQ-1042',
                site: 'Jamshedpur Plant B',
                status: 'Operational',
                badgeType: BadgeType.success,
              ),
              const SizedBox(height: 12),
              _buildEquipmentItem(
                context,
                name: 'Centrifugal Slurry Pump',
                code: 'AE-EQ-1044',
                site: 'Jamshedpur Plant B',
                status: 'Maintenance Required',
                badgeType: BadgeType.warning,
              ),
              const SizedBox(height: 12),
              _buildEquipmentItem(
                context,
                name: 'Air Separation Cold Box',
                code: 'AE-EQ-1090',
                site: 'Pune Chakan Unit 2',
                status: 'Operational',
                badgeType: BadgeType.success,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEquipmentItem(
    BuildContext context, {
    required String name,
    required String code,
    required String site,
    required String status,
    required BadgeType badgeType,
  }) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, AppRoutes.customerEquipmentDetails),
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
                Expanded(child: Text(name, style: TextStyles.titleMd)),
                StatusBadge(label: status, type: badgeType),
              ],
            ),
            const SizedBox(height: 4),
            Text(code, style: TextStyles.monoSm),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(site, style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
                const Icon(Icons.chevron_right, size: 18, color: AppColors.outline),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
