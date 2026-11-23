import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class CustomerMySitesScreen extends StatelessWidget {
  final bool isEmbedded;

  const CustomerMySitesScreen({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: isEmbedded ? null : const CustomAppBar(title: 'My Sites & Plants'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.pageMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isEmbedded) ...[
                Text('Manufacturing Plants & Facilities', style: TextStyles.headlineSm),
                const SizedBox(height: 12),
              ],
              _buildSiteItem(
                context,
                name: 'Jamshedpur Plant B',
                address: 'Sector 3 Industrial Estate, Jamshedpur',
                equipmentCount: '14 Equipment Units',
              ),
              const SizedBox(height: 12),
              _buildSiteItem(
                context,
                name: 'Pune Chakan Unit 2',
                address: 'MIDC Phase 2, Chakan, Pune',
                equipmentCount: '18 Equipment Units',
              ),
              const SizedBox(height: 12),
              _buildSiteItem(
                context,
                name: 'Kalinganagar Steel Complex',
                address: 'Plot 10, Industrial Hub, Odisha',
                equipmentCount: '10 Equipment Units',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSiteItem(
    BuildContext context, {
    required String name,
    required String address,
    required String equipmentCount,
  }) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, AppRoutes.customerSiteDetails),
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
                Text(name, style: TextStyles.titleLg),
                const StatusBadge(label: 'Active Plant', type: BadgeType.success),
              ],
            ),
            const SizedBox(height: 6),
            Text(address, style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(equipmentCount, style: TextStyles.labelSm.copyWith(color: AppColors.primary)),
                const Icon(Icons.chevron_right, size: 18, color: AppColors.outline),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
