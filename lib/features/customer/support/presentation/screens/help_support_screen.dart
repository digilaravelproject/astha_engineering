import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Help & Support'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Contact Astha Engineering Support', style: TextStyles.headlineSm),
            const SizedBox(height: 6),
            Text('24/7 industrial engineering field desk & calibration hotline.', style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.phone, color: AppColors.primary),
                    title: const Text('+91 22 4092 8800'),
                    subtitle: const Text('Toll Free Support Line'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.email, color: AppColors.primary),
                    title: const Text('support@asthaengineering.in'),
                    subtitle: const Text('Technical Audits & Certifications'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.location_on, color: AppColors.primary),
                    title: const Text('Astha House, Nariman Point, Mumbai 400021'),
                    subtitle: const Text('Corporate Headquarters'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
