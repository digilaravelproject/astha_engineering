import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class CustomerProfileScreen extends StatelessWidget {
  final bool isEmbedded;

  const CustomerProfileScreen({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: isEmbedded ? null : const CustomAppBar(title: 'Customer Account'),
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
                      child: Text('VR', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.onPrimary)),
                    ),
                    const SizedBox(height: 12),
                    Text('Vikram Roy', style: TextStyles.headlineSm),
                    const SizedBox(height: 2),
                    Text('Tata Steel Systems • Corporate Client', style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
                    const SizedBox(height: 16),
                    const Divider(height: 1),
                    const SizedBox(height: 14),
                    _buildRow('Email', 'vikram.roy@tatasteel.com'),
                    _buildRow('Phone', '+91 98112 33445'),
                    _buildRow('GSTIN', '27AABCU9603R1ZM'),
                    _buildRow('Account Tier', 'Enterprise Multi-Site AMC'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.help_outline, color: AppColors.primary),
                      title: const Text('Help & Support'),
                      trailing: const Icon(Icons.chevron_right, size: 20),
                      onTap: () => Navigator.pushNamed(context, AppRoutes.customerHelpSupport),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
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
            width: 100,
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
