import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/routes/app_routes.dart';
import 'package:astha_engineering/features/admin/officers/domain/entities/officer_entity.dart';

class OfficerDetailsScreen extends StatelessWidget {
  final OfficerEntity? officer;

  const OfficerDetailsScreen({super.key, this.officer});

  @override
  Widget build(BuildContext context) {
    final off = officer ??
        const OfficerEntity(
          id: 'OFF-018',
          name: 'Rajesh Nair',
          officerCode: 'AE-OFF-018',
          email: 'rajesh.nair@asthaengineering.in',
          phone: '+91 98201 44120',
          activeInspectionsCount: 3,
          completedCount: 142,
        );

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Officer Profile',
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.adminEditOfficer, arguments: off),
          ),
        ],
      ),
      body: SingleChildScrollView(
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
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: AppColors.primaryContainer,
                    child: Text(
                      off.name.substring(0, 2).toUpperCase(),
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(off.name, style: TextStyles.headlineSm),
                  const SizedBox(height: 2),
                  Text(off.officerCode, style: TextStyles.monoSm),
                  const SizedBox(height: 8),
                  const StatusBadge(label: 'Field Active', type: BadgeType.success),
                  const SizedBox(height: 20),
                  const Divider(height: 1),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricTile('ACTIVE ASSIGNMENTS', '${off.activeInspectionsCount}'),
                      ),
                      Container(width: 1, height: 40, color: AppColors.outlineVariant),
                      Expanded(
                        child: _buildMetricTile('COMPLETED AUDITS', '${off.completedCount}'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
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
                  Text('Contact Info', style: TextStyles.titleMd),
                  const SizedBox(height: 12),
                  _buildDetailRow('Email ID', off.email),
                  _buildDetailRow('Mobile Phone', off.phone),
                  _buildDetailRow('Certification', 'ISO 9001 Field Inspector Level 2'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Assign New Task',
              icon: Icons.assignment_add,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.adminAssignInspection),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile(String label, String value) {
    return Column(
      children: [
        Text(label, style: TextStyles.labelSm.copyWith(color: AppColors.outline)),
        const SizedBox(height: 4),
        Text(value, style: TextStyles.headlineMd.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 120,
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
