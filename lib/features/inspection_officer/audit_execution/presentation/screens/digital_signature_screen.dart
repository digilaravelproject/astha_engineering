import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class DigitalSignatureScreen extends StatelessWidget {
  const DigitalSignatureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Digital Signature Sign-off',
        subtitle: 'Step 5 of 5 • Digital Signatures',
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Witness & Officer Endorsement', style: TextStyles.titleLg),
            const SizedBox(height: 4),
            Text('Sign on the digital pad below to certify inspection validity.', style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
            const SizedBox(height: 16),
            // Simulated signature canvas
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                border: Border.all(color: AppColors.outlineVariant, width: 1.5),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Text(
                      '~ Anand Sharma [Digitally Captured] ~',
                      style: TextStyles.titleLg.copyWith(color: AppColors.primary, fontStyle: FontStyle.italic),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: TextButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.clear, size: 16),
                      label: const Text('Clear'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Icon(Icons.security, size: 18, color: AppColors.success),
                const SizedBox(width: 8),
                Text('Cryptographically sealed with GPS & ISO Timestamp', style: TextStyles.bodySm.copyWith(color: AppColors.success)),
              ],
            ),
            const Spacer(),
            CustomButton(
              text: 'Review Inspection Summary',
              icon: Icons.summarize_outlined,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.officerInspectionSummary),
            ),
          ],
        ),
      ),
    );
  }
}
