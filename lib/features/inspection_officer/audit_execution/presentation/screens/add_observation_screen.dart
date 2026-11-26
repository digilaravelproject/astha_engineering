import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class AddObservationScreen extends StatefulWidget {
  const AddObservationScreen({super.key});

  @override
  State<AddObservationScreen> createState() => _AddObservationScreenState();
}

class _AddObservationScreenState extends State<AddObservationScreen> {
  final _observationController = TextEditingController(
    text: 'Minor air leakage detected near coupling flange on secondary discharge line. Filter element shows moderate dust accumulation.',
  );
  String _severity = 'Medium';

  @override
  void dispose() {
    _observationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Observations & Defects', subtitle: 'Step 3 of 5'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Field Observations & Findings', style: TextStyles.titleLg),
            const SizedBox(height: 4),
            Text('Document visual wear, leaks, or anomalies.', style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Detailed Observation Notes',
              controller: _observationController,
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            Text('Severity Classification', style: TextStyles.labelMd),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildSeverityChip('Low', AppColors.success),
                const SizedBox(width: 8),
                _buildSeverityChip('Medium', AppColors.warning),
                const SizedBox(width: 8),
                _buildSeverityChip('Critical', AppColors.error),
              ],
            ),
            const SizedBox(height: 28),
            CustomButton(
              text: 'Next: Overall Condition Rating (Step 4 of 5)',
              icon: Icons.arrow_forward,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.officerOverallCondition),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeverityChip(String label, Color color) {
    final isSelected = _severity == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _severity = label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.15) : AppColors.surface,
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            border: Border.all(
              color: isSelected ? color : AppColors.outlineVariant,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyles.labelMd.copyWith(
              color: isSelected ? color : AppColors.onSurfaceVariant,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}
