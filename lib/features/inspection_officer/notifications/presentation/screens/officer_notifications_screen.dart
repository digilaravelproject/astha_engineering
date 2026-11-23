import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';

class OfficerNotificationsScreen extends StatelessWidget {
  const OfficerNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Officer Alerts'),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        children: [
          _buildItem(
            title: 'New Inspection Assigned',
            body: 'Admin assigned Rotary Screw Compressor audit for 28 Nov 2026.',
            time: '1h ago',
            isNew: true,
          ),
          const SizedBox(height: 10),
          _buildItem(
            title: 'Report Synced to Cloud',
            body: 'Certificate RPT-2026-881 successfully uploaded & dispatched.',
            time: '2d ago',
            isNew: false,
          ),
        ],
      ),
    );
  }

  Widget _buildItem({
    required String title,
    required String body,
    required String time,
    required bool isNew,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: AppColors.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.notifications_active_outlined, size: 20, color: AppColors.secondary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: TextStyles.titleMd),
                    Text(time, style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(body, style: TextStyles.bodySm.copyWith(color: AppColors.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
