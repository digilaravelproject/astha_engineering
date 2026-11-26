import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/features/admin/inspections/domain/entities/inspection_entity.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class StartInspectionConfirmationScreen extends StatelessWidget {
  final InspectionEntity? inspection;

  const StartInspectionConfirmationScreen({super.key, this.inspection});

  @override
  Widget build(BuildContext context) {
    // Dynamic or fallback metadata from Aastha Safe Link Engineering templates
    final eqName = inspection?.equipmentName ?? 'Tower Crane / Luffing Crane (Potain MC 205 B)';
    final eqCode = inspection?.equipmentId ?? 'AE-TC-1041';
    final inspCode = inspection?.inspectionCode ?? 'AE-INSP-2026-892';
    final templateId = inspection?.equipmentTypeId ?? 'TOWER_CRANE_LUFFING_CRANE';
    final customerName = inspection?.customerName ?? 'Tata Steel Systems Pvt. Ltd.';
    final siteName = inspection?.siteName ?? 'Jamshedpur Plant B • Bay 2 (Gate 4)';
    final scheduledDate = inspection?.scheduledDate ?? '28 Nov 2026 • 10:00 AM';
    final repName = inspection?.customerRepName ?? 'Ramesh Deshmukh (Operations Lead)';
    final repPhone = inspection?.customerRepPhone ?? '+91 98220 12345';

    // Document code and template name mapping
    String docCode = 'ASLE-CHK-TC-01';
    String auditCategory = 'Tower Crane / Luffing Crane Statutory Audit';
    int checkpointCount = 29;

    if (templateId == 'PASSENGER_MATERIAL_HOIST') {
      docCode = 'ASLE-CHK-MH-02';
      auditCategory = 'Passenger / Material Hoist Safety Audit';
      checkpointCount = 36;
    } else if (templateId == 'ROPE_SUSPENDED_PLATFORM_CRADLES') {
      docCode = 'ASLE-CHK-SRP-03';
      auditCategory = 'Rope Suspended Platform (SRP) / Cradle Audit';
      checkpointCount = 29;
    }

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: const CustomAppBar(title: 'Pre-Audit Verification'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Equipment & Inspection Scope Card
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.secondaryContainer,
                          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                        ),
                        child: const Icon(Icons.precision_manufacturing, color: AppColors.primary, size: 26),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(eqName, style: TextStyles.titleLg),
                            const SizedBox(height: 2),
                            Text('$eqCode • Code: $inspCode', style: TextStyles.monoSm.copyWith(color: AppColors.outline)),
                          ],
                        ),
                      ),
                      const StatusBadge(label: 'Pending', type: BadgeType.warning),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    Icons.rule_folder_outlined,
                    'Audit Type',
                    auditCategory,
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    Icons.description_outlined,
                    'Official Doc Code',
                    docCode,
                    badge: true,
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    Icons.fact_check_outlined,
                    'Evaluation Scope',
                    '$checkpointCount Criteria Points + Dynamic Load Test',
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    Icons.calendar_month_outlined,
                    'Scheduled Timing',
                    scheduledDate,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. Plant / Site Location & Navigation Card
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
                      const Icon(Icons.location_on_outlined, color: AppColors.primary, size: 22),
                      const SizedBox(width: 8),
                      Text('Plant & Site Location', style: TextStyles.titleMd.copyWith(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    siteName,
                    style: TextStyles.titleMd.copyWith(fontWeight: FontWeight.w600, color: AppColors.onSurface),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Plot 42, Heavy Industrial Area, Phase-II, Jamshedpur, Jharkhand - 831001',
                    style: TextStyles.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.successContainer.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.gps_fixed, size: 14, color: AppColors.success),
                        const SizedBox(width: 6),
                        Text(
                          'GPS Geofence Verified: On-Site (Accuracy: ±3m)',
                          style: TextStyles.monoSm.copyWith(color: AppColors.success, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Direct GPS Navigation Button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Opening plant site GPS route navigation...'),
                            backgroundColor: AppColors.primary,
                            duration: Duration(seconds: 1),
                          ),
                        );
                        Navigator.pushNamed(context, AppRoutes.officerSiteMap);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                        ),
                      ),
                      icon: const Icon(Icons.navigation_outlined, size: 18, color: AppColors.primary),
                      label: Text(
                        'Navigate to Site / Open Map',
                        style: TextStyles.labelMd.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3. Customer Representative & Contact Details Card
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
                      const Icon(Icons.business_outlined, color: AppColors.primary, size: 22),
                      const SizedBox(width: 8),
                      Text('Customer Information', style: TextStyles.titleMd.copyWith(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    customerName,
                    style: TextStyles.titleMd.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Plant Witness: $repName',
                    style: TextStyles.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.phone_outlined, size: 16, color: AppColors.primary),
                          const SizedBox(width: 6),
                          Text(repPhone, style: TextStyles.bodySm.copyWith(fontWeight: FontWeight.w600)),
                        ],
                      ),
                      InkWell(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Calling Plant Witness ($repName): $repPhone'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryContainer,
                            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.call, size: 14, color: AppColors.primary),
                              const SizedBox(width: 4),
                              Text('Call Witness', style: TextStyles.labelSm.copyWith(color: AppColors.primary)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 4. Pre-Audit Safety & LOTO Isolation Protocol
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.warningContainer.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.shield_outlined, size: 20, color: AppColors.warning),
                      const SizedBox(width: 8),
                      Text(
                        'Mandatory Safety Protocol (IS / OSHA)',
                        style: TextStyles.titleMd.copyWith(color: AppColors.onWarningContainer, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• Lockout / Tagout (LOTO) isolation verified with client safety engineer.\n'
                    '• Mandatory PPE: Safety Helmet, Full Body Harness, Steel-toe Boots.\n'
                    '• Site Weather: Clear sky • Wind: 8.4 km/h (Safe for inspection).',
                    style: TextStyles.bodySm.copyWith(color: AppColors.onWarningContainer, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // 5. Main Action Button: Confirm & Begin Checklist
            CustomButton(
              text: 'Confirm & Begin Checklist (Step 1 of 6)',
              icon: Icons.checklist_outlined,
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.officerChecklist,
                  arguments: templateId,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, {bool badge = false}) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.outline),
        const SizedBox(width: 8),
        SizedBox(
          width: 110,
          child: Text(label, style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
        ),
        Expanded(
          child: badge
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryContainer,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    value,
                    style: TextStyles.monoSm.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                  ),
                )
              : Text(
                  value,
                  style: TextStyles.bodySm.copyWith(fontWeight: FontWeight.w600, color: AppColors.onSurface),
                ),
        ),
      ],
    );
  }
}
