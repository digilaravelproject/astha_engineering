import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/features/admin/inspections/domain/entities/inspection_entity.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class MyAssignedInspectionsScreen extends StatelessWidget {
  final bool isEmbedded;

  const MyAssignedInspectionsScreen({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    final inspections = [
      const InspectionEntity(
        id: 'AE-INSP-2026-892',
        inspectionCode: 'AE-INSP-2026-892',
        equipmentId: 'AE-TC-1041',
        equipmentName: 'Tower Crane / Luffing Crane (Potain MC 205 B)',
        equipmentTypeId: 'TOWER_CRANE_LUFFING_CRANE',
        siteId: 'SITE-01',
        siteName: 'Jamshedpur Plant B • Bay 2 (Gate 4)',
        customerId: 'CUST-01',
        customerName: 'Tata Steel Systems Pvt. Ltd.',
        officerId: 'OFF-01',
        officerName: 'Vikram Sharma',
        scheduledDate: 'Today, 10:00 AM',
        status: 'Pending',
        condition: 'Operational',
        customerRepName: 'Praveen Mehta (EHS Safety Head)',
        customerRepPhone: '+91 98765 43210',
      ),
      const InspectionEntity(
        id: 'AE-INSP-2026-894',
        inspectionCode: 'AE-INSP-2026-894',
        equipmentId: 'AE-MH-2035',
        equipmentName: 'Passenger & Material Hoist (Alimak SC45/30)',
        equipmentTypeId: 'PASSENGER_MATERIAL_HOIST',
        siteId: 'SITE-02',
        siteName: 'L&T Metro Construction • Station 12',
        customerId: 'CUST-02',
        customerName: 'Larsen & Toubro ECC',
        officerId: 'OFF-01',
        officerName: 'Vikram Sharma',
        scheduledDate: 'Today, 02:30 PM',
        status: 'Scheduled',
        condition: 'Operational',
        customerRepName: 'Sunil Verma (Plant Supervisor)',
        customerRepPhone: '+91 98112 33445',
      ),
      const InspectionEntity(
        id: 'AE-INSP-2026-901',
        inspectionCode: 'AE-INSP-2026-901',
        equipmentId: 'AE-SRP-3012',
        equipmentName: 'Rope Suspended Platform (ZLP 800 Cradle)',
        equipmentTypeId: 'ROPE_SUSPENDED_PLATFORM_CRADLES',
        siteId: 'SITE-03',
        siteName: 'DLF Cybercity Phase III • Tower C',
        customerId: 'CUST-03',
        customerName: 'DLF Assets Limited',
        officerId: 'OFF-01',
        officerName: 'Vikram Sharma',
        scheduledDate: 'Tomorrow, 11:00 AM',
        status: 'Critical Alert',
        condition: 'Needs Repair',
        isCritical: true,
        customerRepName: 'Rajesh Nair (Safety Engineer)',
        customerRepPhone: '+91 97451 98765',
      ),
    ];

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
              ...inspections.map((insp) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildVisitCard(context, inspection: insp),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVisitCard(
    BuildContext context, {
    required InspectionEntity inspection,
  }) {
    final isCritical = inspection.isCritical;
    final isPending = inspection.status == 'Pending';

    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.officerInspectionDetails,
        arguments: inspection,
      ),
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
                Text(inspection.inspectionCode, style: TextStyles.monoSm.copyWith(fontWeight: FontWeight.bold)),
                StatusBadge(
                  label: inspection.status,
                  type: isCritical ? BadgeType.error : (isPending ? BadgeType.warning : BadgeType.info),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(inspection.equipmentName, style: TextStyles.titleLg),
            const SizedBox(height: 4),
            Text('${inspection.customerName} • ${inspection.siteName}',
                style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 16, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text(
                      inspection.scheduledDate,
                      style: TextStyles.bodySm.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.officerStartInspection,
                    arguments: inspection,
                  ),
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
