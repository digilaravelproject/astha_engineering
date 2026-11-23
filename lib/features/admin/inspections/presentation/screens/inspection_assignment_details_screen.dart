import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/routes/app_routes.dart';
import 'package:astha_engineering/features/admin/inspections/domain/entities/inspection_entity.dart';

class InspectionAssignmentDetailsScreen extends StatelessWidget {
  final InspectionEntity? inspection;

  const InspectionAssignmentDetailsScreen({super.key, this.inspection});

  @override
  Widget build(BuildContext context) {
    final insp = inspection ??
        const InspectionEntity(
          id: 'INSP-892',
          inspectionCode: 'AE-INSP-892',
          equipmentId: 'EQ-1042',
          equipmentName: 'Rotary Screw Compressor',
          siteId: 'SITE-001',
          siteName: 'Jamshedpur Plant B',
          customerId: 'CUST-001',
          customerName: 'Tata Steel Systems',
          officerId: 'OFF-018',
          officerName: 'Rajesh Nair',
          scheduledDate: '25 Nov 2026',
          status: 'Pending',
          condition: 'Good',
          remarks: 'Quarterly scheduled check for vibration and pressure seals.',
          summary: 'Dispatched to field officer.',
        );

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Assignment Details',
        subtitle: insp.inspectionCode,
      ),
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
                      Text(insp.inspectionCode, style: TextStyles.titleLg),
                      const StatusBadge(label: 'Assigned', type: BadgeType.info),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  _buildRow('Equipment', insp.equipmentName),
                  _buildRow('Customer', insp.customerName),
                  _buildRow('Site', insp.siteName),
                  _buildRow('Assigned Officer', insp.officerName, isPrimary: true),
                  _buildRow('Scheduled Date', insp.scheduledDate, isBold: true),
                  _buildRow('Scope / Notes', insp.remarks ?? 'N/A'),
                ],
              ),
            ),
            const SizedBox(height: 24),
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
                    text: 'View Details',
                    icon: Icons.fact_check_outlined,
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.adminInspectionDetails, arguments: insp),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isPrimary = false, bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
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
                color: isPrimary ? AppColors.primary : AppColors.onSurface,
                fontWeight: isBold || isPrimary ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
