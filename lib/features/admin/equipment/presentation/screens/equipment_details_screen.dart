import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/routes/app_routes.dart';
import 'package:astha_engineering/features/admin/equipment/domain/entities/equipment_entity.dart';

class EquipmentDetailsScreen extends StatelessWidget {
  final EquipmentEntity? equipment;

  const EquipmentDetailsScreen({super.key, this.equipment});

  @override
  Widget build(BuildContext context) {
    final eq = equipment ??
        const EquipmentEntity(
          id: 'EQ-1042',
          name: 'Rotary Screw Compressor',
          equipmentCode: 'AE-EQ-1042',
          serialNumber: 'RSC-2024-8841',
          customerId: 'CUST-001',
          customerName: 'Tata Steel Systems',
          siteId: 'SITE-001',
          siteName: 'Jamshedpur Plant B',
          category: 'Compressors',
          manufacturer: 'Atlas Copco India Ltd.',
          installationDate: '15 Jan 2024',
          status: 'Operational',
          condition: 'Good',
          lastInspectionDate: '24 Oct 2026',
          nextInspectionDate: '25 Nov 2026',
          specifications: {
            'Capacity': '750 CFM',
            'Pressure': '10.5 Bar',
            'Motor Power': '110 kW',
            'Operating Voltage': '415V, 3 Phase',
          },
        );

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Equipment Details',
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.adminEditEquipment, arguments: eq),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Overview Card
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
                        child: Text(eq.name, style: TextStyles.headlineSm),
                      ),
                      StatusBadge(
                        label: eq.status,
                        type: eq.status == 'Critical' ? BadgeType.error : BadgeType.success,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(eq.equipmentCode, style: TextStyles.monoSm),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  _buildDetailRow('Customer', eq.customerName),
                  _buildDetailRow('Site / Location', eq.siteName),
                  _buildDetailRow('Serial Number', eq.serialNumber, isMono: true),
                  _buildDetailRow('Manufacturer', eq.manufacturer),
                  _buildDetailRow('Installed Date', eq.installationDate),
                  _buildDetailRow('Last Inspection', eq.lastInspectionDate ?? 'N/A'),
                  _buildDetailRow('Next Due Inspection', eq.nextInspectionDate ?? 'Unscheduled', isBold: true),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Technical Specifications
            if (eq.specifications.isNotEmpty)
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
                    Text('Technical Specifications', style: TextStyles.titleMd),
                    const SizedBox(height: 12),
                    ...eq.specifications.entries.map(
                      (e) => _buildDetailRow(e.key, e.value),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),

            // Actions: Assign Inspection, View History
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Inspection History',
                    variant: ButtonVariant.secondary,
                    icon: Icons.history,
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.adminEquipmentHistory, arguments: eq),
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

  Widget _buildDetailRow(String label, String value, {bool isMono = false, bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(label, style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
          ),
          Expanded(
            child: Text(
              value,
              style: isMono
                  ? TextStyles.monoSm
                  : TextStyles.bodyMd.copyWith(
                      color: AppColors.onSurface,
                      fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
