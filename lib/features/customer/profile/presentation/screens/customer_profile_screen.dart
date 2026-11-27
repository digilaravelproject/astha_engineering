import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/features/common/auth/presentation/widgets/profile_content_body.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class CustomerProfileScreen extends StatelessWidget {
  final bool isEmbedded;

  const CustomerProfileScreen({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: isEmbedded ? null : const CustomAppBar(title: 'Customer Account'),
      body: SafeArea(
        child: ProfileContentBody(
          extraMenuCard: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: ListTile(
              leading: const Icon(Icons.help_outline, color: AppColors.primary),
              title: const Text('Help & Support'),
              trailing: const Icon(Icons.chevron_right, size: 20),
              onTap: () => Navigator.pushNamed(context, AppRoutes.customerHelpSupport),
            ),
          ),
        ),
      ),
    );
  }
}
