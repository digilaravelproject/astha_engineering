import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/utils/pdf_launcher_helper.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/routes/app_routes.dart';
import 'package:astha_engineering/features/admin/equipment/domain/entities/equipment_entity.dart';
import 'package:astha_engineering/features/admin/equipment/presentation/bloc/equipment_bloc.dart';

class EquipmentDetailsScreen extends StatefulWidget {
  final EquipmentEntity? equipment;

  const EquipmentDetailsScreen({super.key, this.equipment});

  @override
  State<EquipmentDetailsScreen> createState() => _EquipmentDetailsScreenState();
}

class _EquipmentDetailsScreenState extends State<EquipmentDetailsScreen> {
  @override
  void initState() {
    super.initState();
    final id = widget.equipment?.id;
    if (id != null && id.isNotEmpty) {
      context.read<EquipmentBloc>().add(LoadEquipmentDetailsEvent(id));
    }
  }

  EquipmentEntity? _resolveEquipment(EquipmentState state) {
    final targetId = widget.equipment?.id;
    if (targetId != null && state.selectedEquipment?.id == targetId) {
      return state.selectedEquipment;
    }
    if (targetId != null) {
      for (final item in state.equipment) {
        if (item.id == targetId) return item;
      }
    }
    return widget.equipment ?? state.selectedEquipment;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EquipmentBloc, EquipmentState>(
      builder: (context, state) {
        final eq = _resolveEquipment(state);
        if (eq == null) {
          return const Scaffold(
            appBar: CustomAppBar(title: 'Equipment Details'),
            body: Center(child: Text('Equipment details unavailable')),
          );
        }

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
                        type: eq.status.toLowerCase() == 'inactive'
                            ? BadgeType.neutral
                            : BadgeType.success,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(eq.equipmentCode, style: TextStyles.monoSm),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  _buildDetailRow('Customer', eq.customerName.isNotEmpty ? eq.customerName : 'N/A'),
                  _buildDetailRow('Site / Location', eq.siteName.isNotEmpty ? eq.siteName : 'N/A'),
                  _buildDetailRow('Serial Number', eq.serialNumber.isNotEmpty ? eq.serialNumber : 'N/A', isMono: true),
                  _buildDetailRow('Manufacturer', eq.manufacturer.isNotEmpty ? eq.manufacturer : 'N/A'),
                  _buildDetailRow('Condition Status', eq.condition.isNotEmpty ? eq.condition : 'N/A'),
                  _buildDetailRow('Installed Date', eq.installationDate.isNotEmpty ? eq.installationDate : 'N/A'),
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
            const SizedBox(height: 16),

            // Site Details Card
            if (eq.siteName.isNotEmpty || eq.siteAddress.isNotEmpty)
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
                    Text('Site Details', style: TextStyles.titleMd),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      'Site Name',
                      eq.siteName.isNotEmpty ? eq.siteName : 'N/A',
                    ),
                    if (eq.siteAddress.isNotEmpty)
                      _buildDetailRow('Address', eq.siteAddress),
                  ],
                ),
              ),
            if (eq.siteName.isNotEmpty || eq.siteAddress.isNotEmpty)
              const SizedBox(height: 16),

            // Customer Details Card
            if (eq.customerName.isNotEmpty)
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
                    Text('Customer Details', style: TextStyles.titleMd),
                    const SizedBox(height: 12),
                    _buildDetailRow('Company Name', eq.customerName),
                    if (eq.customerContactPerson.isNotEmpty)
                      _buildDetailRow('Contact Person', eq.customerContactPerson),
                    if (eq.customerEmail.isNotEmpty)
                      _buildDetailRow('Email', eq.customerEmail),
                    if (eq.customerPhone.isNotEmpty)
                      _buildDetailRow('Mobile', eq.customerPhone),
                    if (eq.customerAddress.isNotEmpty)
                      _buildDetailRow('Billing Address', eq.customerAddress),
                  ],
                ),
              ),
            if (eq.customerName.isNotEmpty) const SizedBox(height: 16),

            // Certificates Card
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
                  Text(
                    'Certificates (${eq.certificates.length})',
                    style: TextStyles.titleMd,
                  ),
                  const SizedBox(height: 12),
                  if (eq.certificates.isEmpty)
                    Text(
                      'No certificates available',
                      style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                    )
                  else
                    ...eq.certificates.map(
                      (c) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: () =>
                              PdfLauncherHelper.openPdf(context, c.fileUrl),
                          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerLow,
                              borderRadius:
                                  BorderRadius.circular(AppSizes.radiusSm),
                              border: Border.all(color: AppColors.outlineVariant),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.picture_as_pdf_outlined,
                                  color: AppColors.primary,
                                  size: 22,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(c.title, style: TextStyles.labelMd),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${c.certificateNumber} • Issued: ${c.issuedAt}',
                                        style: TextStyles.bodySm
                                            .copyWith(color: AppColors.outline),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.download_outlined,
                                    color: AppColors.primary,
                                    size: 20,
                                  ),
                                  tooltip: 'Download PDF',
                                  onPressed: () => PdfLauncherHelper.downloadPdf(
                                    context,
                                    url: c.fileUrl,
                                    fileName: c.certificateNumber.isNotEmpty
                                        ? c.certificateNumber
                                        : 'certificate',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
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
      },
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
