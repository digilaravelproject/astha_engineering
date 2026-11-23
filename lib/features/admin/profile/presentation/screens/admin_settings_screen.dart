import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';

class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Settings & Security'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    value: true,
                    onChanged: (val) {},
                    title: const Text('Push Notifications for High Critical Alerts'),
                    activeThumbColor: AppColors.primary,
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: true,
                    onChanged: (val) {},
                    title: const Text('Biometric Fingerprint / Face ID Unlock'),
                    activeThumbColor: AppColors.primary,
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: false,
                    onChanged: (val) {},
                    title: const Text('Dark Mode (Testing preview)'),
                    activeThumbColor: AppColors.primary,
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
