import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class OfficerProfileScreen extends StatelessWidget {
  final bool isEmbedded;

  const OfficerProfileScreen({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: isEmbedded ? null : const CustomAppBar(title: 'Officer Profile'),
      body: SafeArea(
        child: SingleChildScrollView(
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
                  children: [
                    const CircleAvatar(
                      radius: 36,
                      backgroundColor: AppColors.primary,
                      child: Text('RN', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.onPrimary)),
                    ),
                    const SizedBox(height: 12),
                    Text('Rajesh Nair', style: TextStyles.headlineSm),
                    const SizedBox(height: 2),
                    Text('Field Inspection Officer • AE-OFF-018', style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
                    const SizedBox(height: 16),
                    const Divider(height: 1),
                    const SizedBox(height: 14),
                    _buildRow('Email', 'rajesh.nair@asthaengineering.in'),
                    _buildRow('Mobile', '+91 98201 44120'),
                    _buildRow('Field Region', 'Eastern Industrial Zone (Jharkhand / Bengal)'),
                    _buildRow('Badge Level', 'Level 2 Ultrasonic & NDT Inspector'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: 'Sign Out',
                variant: ButtonVariant.destructive,
                icon: Icons.logout,
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (r) => false);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
          ),
          Expanded(
            child: Text(value, style: TextStyles.bodyMd.copyWith(color: AppColors.onSurface)),
          ),
        ],
      ),
    );
  }
}
