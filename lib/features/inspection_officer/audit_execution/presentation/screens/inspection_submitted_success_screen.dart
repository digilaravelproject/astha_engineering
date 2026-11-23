import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class InspectionSubmittedSuccessScreen extends StatelessWidget {
  const InspectionSubmittedSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.pageMargin),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: AppColors.successContainer,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle, size: 48, color: AppColors.success),
              ),
              const SizedBox(height: 24),
              Text(
                'Inspection Submitted Successfully!',
                style: TextStyles.headlineSm.copyWith(color: AppColors.onSurface, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Audit Certificate RPT-2026-892 has been issued and transmitted to the client.',
                style: TextStyles.bodyMd.copyWith(color: AppColors.outline),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 36),
              CustomButton(
                text: 'Preview Generated PDF Certificate',
                icon: Icons.picture_as_pdf,
                onPressed: () => Navigator.pushNamed(context, AppRoutes.officerGeneratedReport),
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: 'Return to Officer Home',
                variant: ButtonVariant.outline,
                icon: Icons.home,
                onPressed: () => Navigator.pushNamedAndRemoveUntil(context, AppRoutes.officerHome, (r) => false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
