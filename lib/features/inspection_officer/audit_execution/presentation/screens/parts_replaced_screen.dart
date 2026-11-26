import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class PartsReplacedScreen extends StatelessWidget {
  const PartsReplacedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Parts Replaced & Serviced', subtitle: 'Maintenance & Serviced Parts'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Components Changed During Audit', style: TextStyles.titleLg),
            const SizedBox(height: 12),
            _buildPartItem(
              partName: 'Nitrile Flange Gasket Seal (Pack of 2)',
              partNumber: 'OEM-AT-4482',
              quantity: '2 Units',
              costStatus: 'Covered under AMC contract',
            ),
            const SizedBox(height: 10),
            _buildPartItem(
              partName: 'Synthetic Lubrication Oil (ISO VG 46)',
              partNumber: 'LUB-46-5L',
              quantity: '5 Litres',
              costStatus: 'Client provided inventory',
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Next: Overall Equipment Condition',
              icon: Icons.arrow_forward,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.officerOverallCondition),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPartItem({
    required String partName,
    required String partNumber,
    required String quantity,
    required String costStatus,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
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
              Expanded(child: Text(partName, style: TextStyles.titleMd)),
              Text(quantity, style: TextStyles.labelMd.copyWith(color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 4),
          Text('Part No: $partNumber', style: TextStyles.monoSm),
          const SizedBox(height: 6),
          Text(costStatus, style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
        ],
      ),
    );
  }
}
