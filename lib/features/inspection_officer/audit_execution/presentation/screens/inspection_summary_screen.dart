import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/features/common/equipment_templates/domain/entities/equipment_template_entity.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class InspectionSummaryScreen extends StatefulWidget {
  final EquipmentTemplateEntity? template;

  const InspectionSummaryScreen({super.key, this.template});

  @override
  State<InspectionSummaryScreen> createState() =>
      _InspectionSummaryScreenState();
}

class _InspectionSummaryScreenState extends State<InspectionSummaryScreen> {
  // Equipment type selector: 0 = Tower Crane, 1 = Hoist, 2 = Cradles
  int _selectedEquipmentIndex = 0;

  @override
  void initState() {
    super.initState();
    if (widget.template != null) {
      final tId = widget.template!.id.toUpperCase();
      if (tId.contains('HOIST')) {
        _selectedEquipmentIndex = 1;
      } else if (tId.contains('CRADLE') ||
          tId.contains('ROPE') ||
          tId.contains('PLATFORM')) {
        _selectedEquipmentIndex = 2;
      } else {
        _selectedEquipmentIndex = 0;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasTests = _selectedEquipmentIndex == 0; // Tower Crane has tests
    final hasAdditionalInfo =
        _selectedEquipmentIndex != 0; // Hoist & Cradles have additionalInfo

    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Review Audit Summary',
        subtitle: 'Final Verification & Report Submission',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.pageMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Equipment Switcher Tab Bar (Preview Crane / Hoist / Cradles)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: Row(
                  children: [
                    _buildEquipmentTab(
                      0,
                      'Tower Crane',
                      Icons.precision_manufacturing,
                    ),
                    _buildEquipmentTab(
                      1,
                      'Material Hoist',
                      Icons.elevator,
                    ),
                    _buildEquipmentTab(
                      2,
                      'Cradles (SRP)',
                      Icons.construction,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 1. Executive Overview Card
              _buildExecutiveSummaryCard(),
              const SizedBox(height: 16),

              // 2. Step 1: Technical Identification & Specifications (All fields)
              _buildTechnicalSpecificationsCard(),
              const SizedBox(height: 16),

              // 3. Step 1: All Checkpoints Evaluation (No checkpoint missed)
              _buildAllCheckpointsCard(),
              const SizedBox(height: 16),

              // 4. Step 1: Specialized Test Verification (Only if equipment has tests)
              if (hasTests) ...[
                _buildSpecializedTestSummaryCard(),
                const SizedBox(height: 16),
              ],

              // 5. Step 1: Additional Statutory Information (Only if equipment has additionalInfo)
              if (hasAdditionalInfo) ...[
                _buildAdditionalObservationsCard(),
                const SizedBox(height: 16),
              ],

              // 6. Step 2: Overall Condition Rating / Result
              _buildOverallGradeCard(),
              const SizedBox(height: 16),

              // 7. Step 3: Digital Signatures & Endorsements
              _buildSignaturesCard(),
              const SizedBox(height: 28),

              // Submit Button
              CustomButton(
                text: 'Submit Official Inspection',
                icon: Icons.check_circle,
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.officerSubmitConfirmation,
                ),
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEquipmentTab(int index, String label, IconData icon) {
    final isSelected = _selectedEquipmentIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedEquipmentIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected ? AppColors.primary : AppColors.outline,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: TextStyles.labelSm.copyWith(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? AppColors.primary : AppColors.outline,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExecutiveSummaryCard() {
    final data = _getCurrentEquipmentData();

    return Container(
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
              Text(
                data['inspectionNo'] ?? 'AE-INSP-2026-892',
                style: TextStyles.titleLg,
              ),
              const StatusBadge(label: 'Ready to Submit', type: BadgeType.success),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          _buildSummaryRow('Asset / Equipment:', data['assetName']!),
          _buildSummaryRow('Document Code:', data['docCode']!),
          _buildSummaryRow(
            'Client & Site:',
            'Tata Steel Systems • Jamshedpur Plant B',
          ),
          _buildSummaryRow('Inspected By:', 'Rajesh Nair (AE-OFF-018)'),
          _buildSummaryRow('Checkpoints Evaluated:', data['checkpointsSummary']!),
          _buildSummaryRow('Functional / Load Test:', data['testSummary']!),
          _buildSummaryRow('Overall Grade:', data['gradeSummary']!),
          _buildSummaryRow(
            'Customer Witness:',
            'Anand Sharma (EHS Lead) • Digitally Signed',
          ),
          _buildSummaryRow(
            'Inspector Sign-off:',
            'Rajesh Nair (ASLE-OFF-018) • Digitally Certified',
          ),
        ],
      ),
    );
  }

  Widget _buildTechnicalSpecificationsCard() {
    final specs = _getTechnicalSpecs();

    return Container(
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
              const Icon(Icons.tune, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Step 1: Equipment Identification & Specs (${specs.length} Fields)',
                  style: TextStyles.titleMd.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 12),
          ...specs.entries.map((e) => _buildDetailRow(e.key, e.value)),
        ],
      ),
    );
  }

  Widget _buildAllCheckpointsCard() {
    final checkpoints = _getAllCheckpoints();
    int passedCount = 0;
    int attentionCount = 0;
    int naCount = 0;

    for (final cp in checkpoints) {
      final val = cp['value']!.toLowerCase();
      if (val.startsWith('ok') || val.startsWith('yes') || val.contains('kg') || val.contains('asle-') || val.contains('load')) {
        passedCount++;
      } else if (val.startsWith('not ok') || val.startsWith('no')) {
        attentionCount++;
      } else {
        naCount++;
      }
    }

    return Container(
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
              const Icon(
                Icons.fact_check_outlined,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Step 1: All Checkpoints (${checkpoints.length} Criteria)',
                  style: TextStyles.titleMd.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildMetricPill('$passedCount', 'Passed / Filled', AppColors.success),
              _buildMetricPill('$attentionCount', 'Action Req.', AppColors.warning),
              _buildMetricPill('$naCount', 'N/A', AppColors.outline),
            ],
          ),
          const SizedBox(height: 14),
          ...checkpoints.map(
            (cp) => _buildCheckpointRow(
              cp['code']!,
              cp['title']!,
              cp['value']!,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecializedTestSummaryCard() {
    return Container(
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
              const Icon(Icons.speed, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Step 1: Type of Test Verification',
                  style: TextStyles.titleMd.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 12),
          _buildDetailRow('Selected Test Type:', 'Load Test (Single Choice)'),
          _buildDetailRow('Radius / Distance (M):', '35 M'),
          _buildDetailRow('Load Test Weight (kg):', '2500 kg'),
        ],
      ),
    );
  }

  Widget _buildAdditionalObservationsCard() {
    final code = _selectedEquipmentIndex == 1 ? '3.37' : '3.30';
    final notes = _getAdditionalNotes();

    return Container(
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
              const Icon(
                Icons.note_alt_outlined,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$code  Any Other Important information not covered in check list:',
                  style: TextStyles.titleMd.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Text(
              notes,
              style: TextStyles.bodyMd.copyWith(
                color: AppColors.onSurface,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverallGradeCard() {
    return Container(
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
              const Icon(
                Icons.health_and_safety_outlined,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Step 2: Overall Condition Rating',
                  style: TextStyles.titleMd.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              border: Border.all(color: AppColors.success.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: AppColors.success,
                  size: 26,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Fit for use',
                        style: TextStyles.titleMd.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.success,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Selected from Overall Inspection Result (Radio Selection)',
                        style: TextStyles.bodySm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignaturesCard() {
    return Container(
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
              const Icon(Icons.draw_outlined, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Step 3: Sign-off & Digital Signatures',
                  style: TextStyles.titleMd.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 12),
          _buildSignatureBlock(
            role: '1. Customer / Site Witness Endorsement',
            name: 'Anand Sharma',
            designation: 'Plant Maintenance Lead (EHS)',
            contact: '+91 98221 00456',
            signatureLabel: 'Customer Digital Signature',
            status: 'Digitally Signed',
            badgeColor: AppColors.success,
          ),
          const SizedBox(height: 12),
          _buildSignatureBlock(
            role: '2. Inspection Officer / Auditor Certification',
            name: 'Rajesh Nair',
            designation: 'ASLE-OFF-018 • Senior Safety Auditor',
            contact: 'GPS Locked • ISO 9001 Compliance',
            signatureLabel: 'Inspector / Auditor Digital Signature',
            status: 'Digitally Certified',
            badgeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildSignatureBlock({
    required String role,
    required String name,
    required String designation,
    required String contact,
    required String signatureLabel,
    required String status,
    required Color badgeColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  role,
                  style: TextStyles.labelSm.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  status,
                  style: TextStyles.labelSm.copyWith(
                    color: badgeColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            name,
            style: TextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(
            designation,
            style: TextStyles.bodySm.copyWith(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 2),
          Text(
            contact,
            style: TextStyles.monoSm.copyWith(
              color: AppColors.outline,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.verified, size: 14, color: badgeColor),
              const SizedBox(width: 4),
              Text(
                '$signatureLabel Captured',
                style: TextStyles.labelSm.copyWith(
                  color: badgeColor,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 145,
            child: Text(
              label,
              style: TextStyles.bodySm.copyWith(color: AppColors.outline),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyles.bodyMd.copyWith(
                color: AppColors.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: TextStyles.bodySm.copyWith(color: AppColors.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Text(
              value,
              style: TextStyles.bodySm.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckpointRow(String code, String title, String value) {
    final lower = value.toLowerCase();
    final Color statusColor;
    if (lower.startsWith('not ok') || lower == 'no') {
      statusColor = AppColors.error;
    } else if (lower == 'na' || lower == 'n/a') {
      statusColor = AppColors.outline;
    } else {
      statusColor = AppColors.success;
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.secondaryContainer,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              code,
              style: TextStyles.monoSm.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: TextStyles.bodySm.copyWith(color: AppColors.onSurface),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: statusColor.withValues(alpha: 0.35)),
            ),
            child: Text(
              value,
              style: TextStyles.labelSm.copyWith(
                color: statusColor,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricPill(String count, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            count,
            style: TextStyles.labelSm.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyles.labelSm.copyWith(
              color: color,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Map<String, String> _getCurrentEquipmentData() {
    switch (_selectedEquipmentIndex) {
      case 1:
        return {
          'inspectionNo': 'AE-INSP-2026-914',
          'assetName': 'Passenger / Material Hoist (Alimak Scando 650 XL)',
          'docCode': 'ASLE-CHK-MH-02',
          'checkpointsSummary': '36 Criteria Points Verified',
          'testSummary': 'Drop Test (Load • 2000 kg) Verified',
          'gradeSummary': 'Fit for use',
        };
      case 2:
        return {
          'inspectionNo': 'AE-INSP-2026-955',
          'assetName': 'Rope Suspended Platform (SRP) / Cradles (Shenxi ZLP 630)',
          'docCode': 'ASLE-CHK-RSP-03',
          'checkpointsSummary': '29 Criteria Points Verified',
          'testSummary': 'Load Test (630 kg) Verified',
          'gradeSummary': 'Fit for use',
        };
      case 0:
      default:
        return {
          'inspectionNo': 'AE-INSP-2026-892',
          'assetName': 'Tower Crane / Luffing Crane (Potain MC 205 B)',
          'docCode': 'ASLE-CHK-TC-01',
          'checkpointsSummary': '29 Criteria Points Verified',
          'testSummary': 'Load Test (35 M • 2500 kg) Certified',
          'gradeSummary': 'Fit for use',
        };
    }
  }

  Map<String, String> _getTechnicalSpecs() {
    switch (_selectedEquipmentIndex) {
      case 1: // Passenger / Material Hoist (13 exact JSON fields)
        return {
          '1.1 Name of Manufacturer': 'Alimak Hek',
          '1.2 Hoist Sr. No': 'MH-2024-4412',
          '1.3 Hoist Model No': 'Scando 650 XL',
          '1.4 Safety Lock/Device Sr. No. & Expiry Date': 'SL-90821 • Exp: Dec 2027',
          '1.5 Motor Capacity (KW)': '2 x 11 kW',
          '1.6 Maximum Load Capacity': '2000 kg',
          '1.7 Cage Size': '3.2m x 1.5m x 2.2m',
          '1.8 Installed at': 'Building / Tower',
          '1.9 Hoist Present Working Height': '65 meters',
          '1.10 Travel Speed (m/min)': '36 m/min',
          '1.11 Location': 'Tower A - East Shaft',
          '1.12 SWL / WLL Approved': '2000 kg / 24 Persons',
          '2.1 Manufacturing Date / Date of 1st Use at Site': 'March 2023 / 10 Oct 2024',
        };
      case 2: // SRP / Cradles (16 exact JSON fields)
        return {
          '1.1 Name of Manufacturing': 'Shenxi Machinery',
          '1.2 SRP Sr. No.': 'SRP-2024-8821',
          '1.3 SRP type': 'Powered',
          '1.4 Model No': 'ZLP 630',
          '1.5 Location / Tower Name': 'Tower C - North Facade',
          '1.6 Motor Capacity (Qty x kW)': '2 x 1.5 kW',
          '1.7 Present Height': '54 meters',
          '1.8 Hoist Motor Sr. No (L)': 'HM-L-40219',
          '1.9 Safety Lock Sr. No. (L)': 'SL-L-88210',
          '1.10 Hoist Motor Sr. No (R)': 'HM-R-40220',
          '1.11 Safety Lock Sr. No (R)': 'SL-R-88211',
          '1.12 WireRope Dia (Working rope)': '8.3 mm',
          '1.13 Wirerope Dia (Safety rope)': '8.3 mm',
          '1.14 Travelling Speed (m/min)': '9.5 m/min',
          '1.15 Platform Size (L x B)': '6.0m x 0.7m',
          '2.1 Manufacturing Date / Date of 1st Use at Site': 'Jan 2024 / 05 Nov 2024',
        };
      case 0:
      default: // Tower Crane / Luffing Crane (15 exact JSON fields)
        return {
          '1.1 Name of Manufacturer': 'Potain',
          '1.2 Sr. No': 'TC-2024-9982',
          '1.3 Model No': 'MC 205 B',
          '1.4 Crane type': 'Self erecting',
          '1.5 Tip Load Capacity': '1.8 Tonnes',
          '1.6 Hoist Rope Dia': '14 mm',
          '1.7 Trolley Rope Dia': '8 mm',
          '1.8 Maximum Capacity': '10 Tonnes',
          '1.9 Support Level': 'Level 4 (Tied to core)',
          '1.10 Present Height': '78 meters',
          '1.11 Number of Mast (Base & Other)': 'Base: 1, Other: 16',
          '1.12 Mast Size': '1.6m x 1.6m x 3.0m',
          '1.13 Location Tower Name': 'Tower B - West Wing',
          '1.14 Boom Length': '55 meters',
          '2.1 Manufacturing Date / Date of 1st Use at Site': 'March 2022 / 15 Nov 2024',
        };
    }
  }

  List<Map<String, String>> _getAllCheckpoints() {
    switch (_selectedEquipmentIndex) {
      case 1: // All 36 Hoist Checkpoints
        return [
          {'code': '3.1', 'title': 'Earthing', 'value': 'Ok'},
          {'code': '3.2', 'title': 'Base Enclosure (Must)', 'value': 'Ok'},
          {'code': '3.3', 'title': 'Landing Gate', 'value': 'Ok'},
          {'code': '3.4', 'title': 'Cage Gate', 'value': 'Ok'},
          {'code': '3.5', 'title': 'Interlocks of landing Gate', 'value': 'Ok'},
          {'code': '3.6', 'title': 'Interlocks of Cage Gate', 'value': 'Ok'},
          {'code': '3.7', 'title': 'Cage/Platform Buffers', 'value': 'Ok'},
          {'code': '3.8', 'title': 'Suspension Rope/Chain & Attachment', 'value': 'NA'},
          {'code': '3.9', 'title': 'Safety Gear (Preventing fall of)', 'value': 'Ok'},
          {'code': '3.10', 'title': 'Brake', 'value': 'Ok'},
          {'code': '3.11', 'title': 'Working of Spur Gearing (Gear Box)', 'value': 'Ok'},
          {'code': '3.12', 'title': 'Other Electrical Equipment', 'value': 'Ok'},
          {'code': '3.13', 'title': 'Any Oil Leakage from Gearbox', 'value': 'Ok'},
          {'code': '3.14', 'title': 'Cable Trolley Functioning', 'value': 'Ok'},
          {'code': '3.15', 'title': 'Motor with Gear box function', 'value': 'Ok'},
          {'code': '3.16', 'title': 'Rack Condition', 'value': 'Ok'},
          {'code': '3.17', 'title': 'Pinion Condition', 'value': 'Ok'},
          {'code': '3.18', 'title': 'Cable Arm Fitting', 'value': 'Ok'},
          {'code': '3.19', 'title': 'Motor Mounting & Fittings', 'value': 'Ok'},
          {'code': '3.20', 'title': 'Lubrication of masts & Racks', 'value': 'Ok'},
          {'code': '3.21', 'title': 'Wall Ties', 'value': 'Ok'},
          {'code': '3.22', 'title': 'Frames Jointing bolts & pin', 'value': 'Ok'},
          {'code': '3.23', 'title': 'Cable connection', 'value': 'Ok'},
          {'code': '3.24', 'title': 'Main switch', 'value': 'Ok'},
          {'code': '3.25', 'title': 'Emergency switch', 'value': 'Ok'},
          {'code': '3.26', 'title': 'Final Limit Switch', 'value': 'Ok'},
          {'code': '3.27', 'title': 'Upper Limit Switch', 'value': 'Ok'},
          {'code': '3.28', 'title': 'Lower Limit switch', 'value': 'Ok'},
          {'code': '3.29', 'title': 'Door limit switch (Entry)', 'value': 'Ok'},
          {'code': '3.30', 'title': 'Door limit switch (Exit)', 'value': 'Ok'},
          {'code': '3.31', 'title': 'Micro limit switch', 'value': 'Ok'},
          {'code': '3.32', 'title': 'Load Indicator', 'value': 'Ok'},
          {'code': '3.33', 'title': 'Overload Alarm', 'value': 'Ok'},
          {'code': '3.34', 'title': 'ELCB', 'value': 'Ok'},
          {'code': '3.35', 'title': 'Drop Test with Load / no load', 'value': 'Load • 2000 kg'},
          {'code': '3.36', 'title': 'Drop Test Report', 'value': 'ASLE-DT-2026-09'},
        ];
      case 2: // All 29 SRP / Cradles Checkpoints
        return [
          {'code': '3.1', 'title': 'Frames jointing Bolts & Pin', 'value': 'Ok'},
          {'code': '3.2', 'title': 'Oil Leakage', 'value': 'Ok'},
          {'code': '3.3', 'title': 'Self Braking of Motors', 'value': 'Ok'},
          {'code': '3.4', 'title': 'Motor Synchronizing System', 'value': 'Ok'},
          {'code': '3.5', 'title': 'Motor with Gear Box Function', 'value': 'Ok'},
          {'code': '3.6', 'title': 'Wire Rope Condition', 'value': 'Ok'},
          {'code': '3.7', 'title': 'Hammer Weight Fitting', 'value': 'Ok'},
          {'code': '3.8', 'title': 'Excess Rope Properly Stored', 'value': 'Ok'},
          {'code': '3.9', 'title': 'Motor Mounting & Frame Tightness', 'value': 'Ok'},
          {'code': '3.10', 'title': 'Roof top Devices Position', 'value': 'Ok'},
          {'code': '3.11', 'title': 'Roof top Devices Tightness', 'value': 'Ok'},
          {'code': '3.12', 'title': 'Reinforce wire rope Tightness', 'value': 'Ok'},
          {'code': '3.13', 'title': 'Counter Weight', 'value': 'Ok'},
          {'code': '3.14', 'title': 'Counter Weight locking', 'value': 'Ok'},
          {'code': '3.15', 'title': 'GearBox Covers', 'value': 'Ok'},
          {'code': '3.16', 'title': 'Wall Guide Roller', 'value': 'NA'},
          {'code': '3.17', 'title': 'Caster wheel', 'value': 'Ok'},
          {'code': '3.18', 'title': 'Main Power Supply Cable', 'value': 'Ok'},
          {'code': '3.19', 'title': 'Cable Connectors', 'value': 'Ok'},
          {'code': '3.20', 'title': 'Main Switch Functioning', 'value': 'Ok'},
          {'code': '3.21', 'title': 'Emergency Switch', 'value': 'Ok'},
          {'code': '3.22', 'title': 'Socket & Plug', 'value': 'Ok'},
          {'code': '3.23', 'title': 'Upper stopper for limit', 'value': 'Ok'},
          {'code': '3.24', 'title': 'Limit Switch Functioning (L)', 'value': 'Ok'},
          {'code': '3.25', 'title': 'Limit Switch Functioning (R)', 'value': 'Ok'},
          {'code': '3.26', 'title': 'Safety Device Functioning (L)', 'value': 'Ok'},
          {'code': '3.27', 'title': 'Safety Device Functioning (R)', 'value': 'Ok'},
          {'code': '3.28', 'title': 'Safety Rope Provided', 'value': 'Ok'},
          {'code': '3.29', 'title': 'Load Test (kg)', 'value': '630 kg'},
        ];
      case 0:
      default: // All 29 Tower Crane Checkpoints
        return [
          {'code': '3.1', 'title': 'Earthing', 'value': 'Ok'},
          {'code': '3.2', 'title': 'Input Supply Vol/Amps', 'value': 'Ok'},
          {'code': '3.3', 'title': 'Cable Joints and Connections', 'value': 'Ok'},
          {'code': '3.4', 'title': 'Foundation (Enclosure)', 'value': 'Ok'},
          {'code': '3.5', 'title': 'Mast Joint', 'value': 'Ok'},
          {'code': '3.6', 'title': 'Mast Joint Pins', 'value': 'Ok'},
          {'code': '3.7', 'title': 'Wall Ties (Standard/Modified)', 'value': 'Ok'},
          {'code': '3.8', 'title': 'Total Protection system Functioning', 'value': 'Ok'},
          {'code': '3.9', 'title': 'Function of master Controller', 'value': 'Ok'},
          {'code': '3.10', 'title': 'Functioning Anemometer', 'value': 'Ok'},
          {'code': '3.11', 'title': 'Functioning of Aviation Lamps', 'value': 'Ok'},
          {'code': '3.12', 'title': 'Lightning Arrestor Fitted Working', 'value': 'Yes'},
          {'code': '3.13', 'title': 'Over Load Alarm', 'value': 'Yes'},
          {'code': '3.14', 'title': 'Trolley Rope & Pulley condition', 'value': 'Ok'},
          {'code': '3.15', 'title': 'Trolley Braking', 'value': 'Ok'},
          {'code': '3.16', 'title': 'Trolley Limit', 'value': 'Ok'},
          {'code': '3.17', 'title': 'Slewing Braking', 'value': 'Ok'},
          {'code': '3.18', 'title': 'Slewing limit Switch', 'value': 'Ok'},
          {'code': '3.19', 'title': 'Lubrication of Slewing gear', 'value': 'Ok'},
          {'code': '3.20', 'title': 'Hoist Rope Condition', 'value': 'Ok'},
          {'code': '3.21', 'title': 'Hoist Rope Drum', 'value': 'Ok'},
          {'code': '3.22', 'title': 'Hoist Limit Switch', 'value': 'Ok'},
          {'code': '3.23', 'title': 'Load Limit Switch', 'value': 'Ok'},
          {'code': '3.24', 'title': 'Luffing Jib Limit Switch', 'value': 'Ok'},
          {'code': '3.25', 'title': 'Hook Latch', 'value': 'Ok'},
          {'code': '3.26', 'title': 'Overall Condition Of Cabin', 'value': 'Ok'},
          {'code': '3.27', 'title': 'Safety Railing on Counter Jib', 'value': 'Ok'},
          {'code': '3.28', 'title': 'Anti Collision Devise', 'value': 'Ok'},
          {'code': '3.29', 'title': 'Operator Trained & Certified', 'value': 'Yes'},
        ];
    }
  }

  String _getAdditionalNotes() {
    switch (_selectedEquipmentIndex) {
      case 1:
        return 'All interlock safety gates at landing levels verified and operational. Drop test brake system inspected with 2000 kg dynamic proof load. No slipping observed.';
      case 2:
        return 'Counter-weights clamped and verified at 1000 kg. Secondary fall arrester anti-tilting locks engage instantaneously during tilt simulation. Safe for building facade operations.';
      case 0:
      default:
        return '';
    }
  }
}
