import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class InspectionSummaryScreen extends StatelessWidget {
  const InspectionSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Review Audit Summary',
        subtitle: 'Final Verification & Report Submission',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.pageMargin),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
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
                        Text('AE-INSP-2026-892', style: TextStyles.titleLg),
                        const StatusBadge(label: 'Ready to Submit', type: BadgeType.success),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    _buildSummaryItem('Asset / Equipment:', 'Tower Crane / Luffing Crane (Potain MC 205 B)'),
                    _buildSummaryItem('Document Code:', 'ASLE-CHK-TC-01'),
                    _buildSummaryItem('Client & Site:', 'Tata Steel Systems • Jamshedpur Plant B'),
                    _buildSummaryItem('Inspected By:', 'Rajesh Nair (AE-OFF-018)'),
                    _buildSummaryItem('Checkpoints Evaluated:', '29 Criteria Points Verified'),
                    _buildSummaryItem('Dynamic Load Test:', 'Safe Working Load (SWL) Certified'),
                    _buildSummaryItem('Overall Grade:', 'Operational (Grade A - Pass)'),
                    _buildSummaryItem('Customer Witness:', 'Anand Sharma (EHS Lead) • Digitally Signed'),
                    _buildSummaryItem('Inspector Sign-off:', 'Rajesh Nair (ASLE-OFF-018) • Digitally Certified'),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              CustomButton(
                text: 'Submit Official Inspection',
                icon: Icons.check_circle,
                onPressed: () => Navigator.pushNamed(context, AppRoutes.officerSubmitConfirmation),
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
          ),
          Expanded(
            child: Text(value, style: TextStyles.bodyMd.copyWith(color: AppColors.onSurface, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
