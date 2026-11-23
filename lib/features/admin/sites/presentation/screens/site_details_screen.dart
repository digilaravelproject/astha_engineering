import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/routes/app_routes.dart';
import 'package:astha_engineering/features/admin/sites/domain/entities/site_entity.dart';

class SiteDetailsScreen extends StatelessWidget {
  final SiteEntity? site;

  const SiteDetailsScreen({super.key, this.site});

  @override
  Widget build(BuildContext context) {
    final s = site ??
        const SiteEntity(
          id: 'SITE-001',
          name: 'Jamshedpur Plant B',
          customerId: 'CUST-001',
          customerName: 'Tata Steel Systems',
          address: 'Sector 3 Industrial Estate, Jamshedpur',
          state: 'Jharkhand',
          totalEquipment: 14,
        );

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Site Details',
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.adminEditSite, arguments: s),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Site Overview Card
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
                      Expanded(
                        child: Text(s.name, style: TextStyles.headlineSm),
                      ),
                      const StatusBadge(label: 'Active', type: BadgeType.success),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.customerName,
                    style: TextStyles.titleMd.copyWith(color: AppColors.primary),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 18, color: AppColors.outline),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${s.address}, ${s.state}',
                          style: TextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Geo Coordinates & Equipment Summary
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
                  Text('Plant Details', style: TextStyles.titleMd),
                  const SizedBox(height: 12),
                  _buildDetailRow('Site ID', s.id, isMono: true),
                  _buildDetailRow('State / Region', s.state),
                  _buildDetailRow('GPS Coordinates', '${s.latitude.toStringAsFixed(4)}° N, ${s.longitude.toStringAsFixed(4)}° E', isMono: true),
                  _buildDetailRow('Total Installed Assets', '${s.totalEquipment} Units'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'View Equipment',
                    variant: ButtonVariant.secondary,
                    icon: Icons.precision_manufacturing,
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.adminEquipment),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Assign Inspection',
                    icon: Icons.add_task,
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.adminAssignInspection),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isMono = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            child: Text(label, style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
          ),
          Expanded(
            child: Text(
              value,
              style: isMono ? TextStyles.monoSm : TextStyles.bodyMd.copyWith(color: AppColors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
