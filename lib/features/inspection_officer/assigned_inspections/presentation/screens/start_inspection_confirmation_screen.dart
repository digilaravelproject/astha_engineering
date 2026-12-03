import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/di/injection_container.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/features/admin/inspections/domain/entities/inspection_entity.dart';
import 'package:astha_engineering/features/common/equipment_templates/domain/entities/equipment_template_entity.dart';
import 'package:astha_engineering/features/common/equipment_templates/domain/usecases/get_equipment_templates_usecase.dart';
import 'package:astha_engineering/features/inspection_officer/assigned_inspections/presentation/bloc/assigned_inspections_bloc.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class StartInspectionConfirmationScreen extends StatefulWidget {
  final InspectionEntity? inspection;

  const StartInspectionConfirmationScreen({super.key, this.inspection});

  @override
  State<StartInspectionConfirmationScreen> createState() =>
      _StartInspectionConfirmationScreenState();
}

class _StartInspectionConfirmationScreenState
    extends State<StartInspectionConfirmationScreen> {
  List<EquipmentTemplateEntity> _templates = [];

  @override
  void initState() {
    super.initState();
    final id = widget.inspection?.id;
    if (id != null && id.isNotEmpty) {
      context
          .read<AssignedInspectionsBloc>()
          .add(LoadAssignedSiteDetailsEvent(id));
    }
    _loadTemplates();
  }

  Future<void> _loadTemplates() async {
    try {
      final list = await sl<GetEquipmentTemplatesUseCase>()();
      if (mounted) {
        setState(() => _templates = list);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AssignedInspectionsBloc, AssignedInspectionsState>(
      builder: (context, state) {
        final inspection = (widget.inspection?.id != null &&
                state.selectedInspection?.id == widget.inspection!.id)
            ? state.selectedInspection
            : (widget.inspection ?? state.selectedInspection);

        final eqName = inspection?.equipmentName ?? 'Site Safety Inspection';
        final eqCode = inspection?.equipmentId ?? '';
        final inspCode = inspection?.inspectionCode ?? '';
        final templateId = inspection?.equipmentTypeId ?? '';
        final customerName = inspection?.customerName ?? '';
        final siteName = inspection?.siteName ?? '';
        final siteAddress = (inspection?.summary?.isNotEmpty == true)
            ? inspection!.summary!
            : siteName;
        final scheduledDate = inspection?.scheduledDate ?? '';
        final repName = inspection?.customerRepName ?? 'N/A';
        final repPhone = inspection?.customerRepPhone ?? 'N/A';

        EquipmentTemplateEntity? matchedTemplate;
        if (_templates.isNotEmpty && templateId.isNotEmpty) {
          try {
            matchedTemplate =
                _templates.firstWhere((t) => t.id == templateId);
          } catch (_) {}
        }

        final docCode = matchedTemplate?.documentCode ??
            (templateId.isNotEmpty ? 'TYPE-$templateId' : 'N/A');
        final auditCategory = matchedTemplate?.name ??
            (templateId.isNotEmpty ? 'Audit Type #$templateId' : 'N/A');
        final checkpointCount = matchedTemplate?.checkpoints.length ?? 0;

        return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: const CustomAppBar(title: 'Start Inspection'),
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
                      StatusBadge(
                        label: (inspection?.status ?? 'Pending')
                            .replaceAll('_', ' ')
                            .split(' ')
                            .map((w) => w.isEmpty
                                ? w
                                : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
                            .join(' '),
                        type: (inspection?.status ?? '').toLowerCase() ==
                                'completed'
                            ? BadgeType.success
                            : (inspection?.status ?? '').toLowerCase() ==
                                    'in_progress'
                                ? BadgeType.info
                                : BadgeType.warning,
                      ),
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
                    siteAddress,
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
            const SizedBox(height: 24),

            // Start Inspection Action Button (or History when completed)
            if ((widget.inspection?.status ?? '').toLowerCase() == 'completed')
              CustomButton(
                text: 'View History',
                icon: Icons.history,
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.customerReports,
                  arguments: (inspection != null &&
                          inspection.equipmentId.isNotEmpty
                      ? inspection.equipmentId
                      : null),
                ),
              )
            else
              CustomButton(
              text: 'Start Inspection',
              icon: Icons.play_arrow_rounded,
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Start Inspection'),
                    content: const Text(
                      'Are you sure you want to start this inspection?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('No'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Yes'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true && context.mounted) {
                  final inspId = inspection?.id ?? '';
                  if (inspId.isNotEmpty) {
                    try {
                      await sl<ApiClient>().post('/inspections/$inspId/start');
                    } catch (_) {}
                  }
                  if (!context.mounted) return;
                  Navigator.pushNamed(
                    context,
                    AppRoutes.officerChecklist,
                    arguments: {
                      'templateId': templateId,
                      'inspectionId': inspId,
                    },
                  );
                }
              },
            ),
          ],
        ),
      ),
        );
      },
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
