import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/certificate_qr_dialog.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/features/admin/reports/domain/entities/report_entity.dart';

class ReportDetailsPreviewScreen extends StatelessWidget {
  final ReportEntity? report;

  const ReportDetailsPreviewScreen({super.key, this.report});

  void _openQrDialog(BuildContext context, ReportEntity r) {
    CertificateQrDialog.show(
      context,
      reportCode: r.reportCode,
      inspectionId: r.inspectionId,
      equipmentName: r.equipmentName,
      clientName: r.customerName,
      siteName: r.siteName,
      officerName: r.officerName,
      generatedDate: r.generatedDate,
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = report ??
        const ReportEntity(
          id: 'RPT-881',
          reportCode: 'RPT-2026-881',
          inspectionId: 'INSP-881',
          equipmentName: 'High-Pressure Steam Boiler',
          siteName: 'Hazira Boiler Bay 4',
          customerName: 'Larsen & Toubro Heavy Engg.',
          officerName: 'Priya Deshpande',
          generatedDate: '21 Nov 2026',
          status: 'Ready',
          fileSize: '2.4 MB',
          pdfUrl: '',
        );

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Report Details',
        subtitle: r.reportCode,
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_2, color: AppColors.primary),
            tooltip: 'Generate QR Code',
            onPressed: () => _openQrDialog(context, r),
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined, color: AppColors.primary),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Sharing report details...')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          children: [
            // Mock PDF Document Page Preview
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                border: Border.all(color: AppColors.outlineVariant),
                boxShadow: const [
                  BoxShadow(color: Color(0x0C124A91), blurRadius: 8, offset: Offset(0, 2)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Icon(Icons.engineering, size: 18, color: AppColors.onPrimary),
                          ),
                          const SizedBox(width: 8),
                          Text('ASTHA ENGINEERING', style: TextStyles.titleMd.copyWith(color: AppColors.primary)),
                        ],
                      ),
                      const StatusBadge(label: 'ISO 9001:2015', type: BadgeType.success),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(thickness: 2, color: AppColors.primary),
                  const SizedBox(height: 12),
                  Text('OFFICIAL INSPECTION & TEST CERTIFICATE', style: TextStyles.titleLg),
                  const SizedBox(height: 4),
                  Text('Certificate No: ${r.reportCode}', style: TextStyles.monoSm),
                  const SizedBox(height: 16),
                  _buildPreviewRow('Client Entity:', r.customerName),
                  _buildPreviewRow('Plant Facility:', r.siteName),
                  _buildPreviewRow('Equipment Inspected:', r.equipmentName),
                  _buildPreviewRow('Field Lead Officer:', r.officerName),
                  _buildPreviewRow('Date of Audit:', r.generatedDate),
                  _buildPreviewRow('Certification Status:', 'COMPLIANT & APPROVED'),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: Text(
                      'This certifies that the industrial equipment referenced above has been rigorously inspected under standard IBR / ASME testing protocols and found to be in safe operating condition.',
                      style: TextStyles.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Digitally Signed by:', style: TextStyles.labelSm.copyWith(color: AppColors.outline)),
                          Text(r.officerName, style: TextStyles.titleMd),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.success),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'OFFICIALLY STAMPED',
                          style: TextStyles.labelSm.copyWith(color: AppColors.success, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Download PDF',
                    icon: Icons.download,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Downloading report (2.4 MB)...'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Share Report',
                    variant: ButtonVariant.secondary,
                    icon: Icons.share,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Opening share dialogue...')),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            CustomButton(
              text: 'Generate QR Code',
              variant: ButtonVariant.outline,
              icon: Icons.qr_code_2,
              onPressed: () => _openQrDialog(context, r),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 150,
            child: Text(label, style: TextStyles.bodySm.copyWith(color: AppColors.outline, fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text(value, style: TextStyles.bodySm.copyWith(color: AppColors.onSurface, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
