import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class CustomerEquipmentDetailsScreen extends StatelessWidget {
  const CustomerEquipmentDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Asset Specifications', subtitle: 'AE-EQ-1042'),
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
                      Text('Rotary Screw Compressor', style: TextStyles.titleLg),
                      const StatusBadge(label: 'Operational', type: BadgeType.success),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Code: AE-EQ-1042 • Serial: RSC-2024-8841', style: TextStyles.monoSm),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  _buildRow('Manufacturer', 'Atlas Copco India Ltd.'),
                  _buildRow('Capacity', '750 CFM @ 10.5 Bar'),
                  _buildRow('Motor Power', '110 kW (415V, 3 Phase)'),
                  _buildRow('Last Audited', '24 Oct 2026 (Passed)'),
                  _buildRow('Next Due Visit', '25 Nov 2026 (Scheduled)'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Audit Reports',
                    variant: ButtonVariant.secondary,
                    icon: Icons.picture_as_pdf,
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.customerReports),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Request Support',
                    icon: Icons.support_agent,
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.customerHelpSupport),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
          ),
          Expanded(
            child: Text(value, style: TextStyles.bodyMd.copyWith(color: AppColors.onSurface)),
          ),
        ],
      ),
    );
  }
}
