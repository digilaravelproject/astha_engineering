import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/routes/app_routes.dart';
import 'package:astha_engineering/features/admin/inspections/domain/entities/inspection_entity.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';

class AllInspectionsScreen extends StatelessWidget {
  const AllInspectionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: CustomAppBar(
        title: 'All Inspections',
        actions: [
          IconButton(
            icon: const Icon(Icons.add_task, color: AppColors.primary),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.adminAssignInspection),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<AdminBloc, AdminState>(
          builder: (context, state) {
            final inspections = state is AdminLoadedState ? state.inspections : <InspectionEntity>[];

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.pageMargin),
              child: Column(
                children: [
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: inspections.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = inspections[index];
                      return _buildInspectionCard(context, item);
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInspectionCard(BuildContext context, InspectionEntity item) {
    BadgeType badgeType = BadgeType.info;
    if (item.status == 'Completed') badgeType = BadgeType.success;
    if (item.status == 'Pending') badgeType = BadgeType.warning;

    return InkWell(
      onTap: () => Navigator.pushNamed(context, AppRoutes.adminInspectionDetails, arguments: item),
      borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
      child: Container(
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
                Text(item.inspectionCode, style: TextStyles.monoSm.copyWith(fontWeight: FontWeight.bold)),
                StatusBadge(label: item.status, type: badgeType),
              ],
            ),
            const SizedBox(height: 6),
            Text(item.equipmentName, style: TextStyles.titleMd),
            const SizedBox(height: 2),
            Text(
              '${item.customerName} • ${item.siteName}',
              style: TextStyles.bodySm.copyWith(color: AppColors.outline),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Officer: ${item.officerName} • ${item.scheduledDate}',
                  style: TextStyles.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                ),
                const Icon(Icons.chevron_right, size: 18, color: AppColors.outline),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
