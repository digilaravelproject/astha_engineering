import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/certificate_qr_dialog.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';

class OfficerGeneratedReportPreviewScreen extends StatelessWidget {
  const OfficerGeneratedReportPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Generated Inspection Certificate'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(18),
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
                      Text('RPT-2026-892', style: TextStyles.monoSm.copyWith(fontWeight: FontWeight.bold)),
                      const StatusBadge(label: 'Official PDF Ready', type: BadgeType.success),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  Text('Rotary Screw Compressor 110kW', style: TextStyles.titleLg),
                  Text('Tata Steel Systems • Jamshedpur Plant B', style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Audit Date: 23 Nov 2026', style: TextStyles.bodySm),
                      Text('File Size: 2.1 MB', style: TextStyles.monoSm),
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
                        const SnackBar(content: Text('Certificate downloaded to device!'), backgroundColor: AppColors.success),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Share',
                    variant: ButtonVariant.secondary,
                    icon: Icons.share,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Sharing document...')),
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
              onPressed: () {
                CertificateQrDialog.show(
                  context,
                  reportCode: 'RPT-2026-892',
                  inspectionId: 'AE-INSP-2026-892',
                  equipmentName: 'Rotary Screw Compressor 110kW',
                  clientName: 'Tata Steel Systems',
                  siteName: 'Jamshedpur Plant B',
                  officerName: 'Rajesh Nair',
                  generatedDate: '23 Nov 2026',
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
