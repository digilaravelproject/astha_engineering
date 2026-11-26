import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class OverallConditionScreen extends StatefulWidget {
  const OverallConditionScreen({super.key});

  @override
  State<OverallConditionScreen> createState() => _OverallConditionScreenState();
}

class _OverallConditionScreenState extends State<OverallConditionScreen> {
  String _selectedGrade = 'A - Operational (Good)';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Overall Condition Rating',
        subtitle: 'Step 2 of 3 • Operational Health',
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.pageMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Overall Equipment Operational Health', style: TextStyles.titleLg),
              const SizedBox(height: 6),
              Text('Assign an authoritative industrial classification.', style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
              const SizedBox(height: 20),
              _buildRadioOption('A - Operational (Good)', 'Passed all mechanical & pressure tolerances without defect.', AppColors.success),
              const SizedBox(height: 10),
              _buildRadioOption('B - Maintenance Required', 'Functional, but preventative maintenance recommended within 30 days.', AppColors.warning),
              const SizedBox(height: 10),
              _buildRadioOption('C - Critical Risk (Immediate Action)', 'Dangerous failure risk or non-compliance detected.', AppColors.error),
              const Spacer(),
              CustomButton(
                text: 'Proceed to Digital Signatures (Step 3 of 3)',
                icon: Icons.draw_outlined,
                onPressed: () => Navigator.pushNamed(context, AppRoutes.officerDigitalSignature),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRadioOption(String title, String description, Color color) {
    final isSelected = _selectedGrade == title;
    return GestureDetector(
      onTap: () => setState(() => _selectedGrade = title),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.1) : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
          border: Border.all(
            color: isSelected ? color : AppColors.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? color : AppColors.outline,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyles.titleMd.copyWith(color: isSelected ? color : AppColors.onSurface)),
                  const SizedBox(height: 4),
                  Text(description, style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
