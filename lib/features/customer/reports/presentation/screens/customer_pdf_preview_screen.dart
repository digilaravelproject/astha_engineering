import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';

class CustomerPdfPreviewScreen extends StatelessWidget {
  const CustomerPdfPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Compliance Certificate Preview'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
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
                      Text('ASTHA ENGINEERING', style: TextStyles.titleLg.copyWith(color: AppColors.primary)),
                      const Icon(Icons.verified, color: AppColors.success),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(thickness: 2, color: AppColors.primary),
                  const SizedBox(height: 12),
                  Text('CERTIFICATE OF CONFORMANCE', style: TextStyles.titleMd),
                  Text('Document ID: RPT-2026-881', style: TextStyles.monoSm),
                  const SizedBox(height: 16),
                  Text('Client: Tata Steel Systems', style: TextStyles.bodyMd),
                  Text('Plant: Hazira Boiler Bay 4', style: TextStyles.bodyMd),
                  Text('Asset: High-Pressure Steam Boiler', style: TextStyles.bodyMd),
                  Text('Audit Status: PASSED & CERTIFIED', style: TextStyles.bodyMd.copyWith(color: AppColors.success, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  Text('Authorized Field Inspector: Priya Deshpande (AE-OFF-004)', style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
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
                        const SnackBar(content: Text('Downloading certificate...'), backgroundColor: AppColors.success),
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
                        const SnackBar(content: Text('Sharing certificate...')),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
