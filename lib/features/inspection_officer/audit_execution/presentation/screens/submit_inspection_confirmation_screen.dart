import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class SubmitInspectionConfirmationScreen extends StatelessWidget {
  const SubmitInspectionConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Submit Confirmation'),
      body: Padding(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.cloud_upload_outlined, size: 38, color: AppColors.primary),
            ),
            const SizedBox(height: 20),
            Text(
              'Submit Inspection Audit?',
              style: TextStyles.headlineMd.copyWith(color: AppColors.onSurface),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Once submitted, the audit record is cryptographically signed and cannot be altered. An official ISO compliance certificate PDF will be generated immediately.',
              style: TextStyles.bodyMd.copyWith(color: AppColors.outline),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 36),
            CustomButton(
              text: 'Confirm & Generate Certificate',
              icon: Icons.check,
              onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.officerSubmissionSuccess),
            ),
            const SizedBox(height: 12),
            CustomButton(
              text: 'Return to Edit',
              variant: ButtonVariant.outline,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
