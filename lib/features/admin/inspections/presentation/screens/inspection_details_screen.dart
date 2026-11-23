import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/routes/app_routes.dart';
import 'package:astha_engineering/features/admin/inspections/domain/entities/inspection_entity.dart';

class InspectionDetailsScreen extends StatelessWidget {
  final InspectionEntity? inspection;

  const InspectionDetailsScreen({super.key, this.inspection});

  @override
  Widget build(BuildContext context) {
    final insp = inspection ??
        const InspectionEntity(
          id: 'INSP-881',
          inspectionCode: 'AE-INSP-881',
          equipmentId: 'EQ-1043',
          equipmentName: 'High-Pressure Steam Boiler',
          siteId: 'SITE-003',
          siteName: 'Hazira Boiler Bay 4',
          customerId: 'CUST-003',
          customerName: 'Larsen & Toubro Heavy Engg.',
          officerId: 'OFF-004',
          officerName: 'Priya Deshpande',
          scheduledDate: '21 Nov 2026',
          completedDate: '21 Nov 2026',
          status: 'Completed',
          condition: 'Operational',
          remarks: 'Steam pressure calibrated at 24.2 kg/cm². Safety valves tested and stamped.',
          summary: 'All parameters conform to IBR 1950 Indian Boiler Regulations standard.',
        );

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Inspection Audit Details',
        subtitle: insp.inspectionCode,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status & Scope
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
                      Text(insp.inspectionCode, style: TextStyles.titleLg),
                      StatusBadge(
                        label: insp.status,
                        type: insp.status == 'Completed' ? BadgeType.success : BadgeType.warning,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  _buildRow('Equipment', insp.equipmentName),
                  _buildRow('Customer', insp.customerName),
                  _buildRow('Site / Plant', insp.siteName),
                  _buildRow('Field Officer', insp.officerName),
                  _buildRow('Inspection Date', insp.scheduledDate),
                  _buildRow('Condition', insp.condition, isSuccess: true),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Findings & Remarks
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
                  Text('Observations & Summary', style: TextStyles.titleMd),
                  const SizedBox(height: 10),
                  Text(
                    insp.remarks ?? 'No specific remarks recorded.',
                    style: TextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                  ),
                  if (insp.summary != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      insp.summary!,
                      style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Reschedule',
                    variant: ButtonVariant.secondary,
                    icon: Icons.edit_calendar,
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.adminRescheduleInspection, arguments: insp),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'View PDF Report',
                    icon: Icons.picture_as_pdf_outlined,
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.adminReportDetails),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isSuccess = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyles.bodyMd.copyWith(
                color: isSuccess ? AppColors.success : AppColors.onSurface,
                fontWeight: isSuccess ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
