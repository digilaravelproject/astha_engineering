import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/routes/app_routes.dart';
import 'package:astha_engineering/features/admin/equipment/domain/entities/equipment_entity.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';

class EquipmentListScreen extends StatelessWidget {
  const EquipmentListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: CustomAppBar(
        title: 'Equipment Inventory',
        actions: [
          IconButton(
            icon: const Icon(Icons.add_box_outlined, color: AppColors.primary),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.adminAddEquipment),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<AdminBloc, AdminState>(
          builder: (context, state) {
            final equipmentList = state is AdminLoadedState ? state.equipment : <EquipmentEntity>[];

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.pageMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip('All (${equipmentList.length})', isSelected: true),
                        const SizedBox(width: 8),
                        _buildFilterChip('Operational', isSelected: false),
                        const SizedBox(width: 8),
                        _buildFilterChip('Maintenance', isSelected: false),
                        const SizedBox(width: 8),
                        _buildFilterChip('Critical (5)', isSelected: false, isError: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: equipmentList.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = equipmentList[index];
                      return _buildEquipmentCard(context, item);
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

  Widget _buildFilterChip(String label, {bool isSelected = false, bool isError = false}) {
    Color bg = isSelected ? AppColors.primary : AppColors.surface;
    Color fg = isSelected ? AppColors.onPrimary : AppColors.onSurfaceVariant;
    if (isError) {
      bg = AppColors.errorContainer;
      fg = AppColors.onErrorContainer;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(
          color: isSelected ? AppColors.primary : (isError ? AppColors.error : AppColors.outlineVariant),
        ),
      ),
      child: Text(label, style: TextStyles.labelSm.copyWith(color: fg)),
    );
  }

  Widget _buildEquipmentCard(BuildContext context, EquipmentEntity item) {
    BadgeType badgeType = BadgeType.success;
    if (item.status == 'Critical') badgeType = BadgeType.error;
    if (item.status == 'Maintenance Required') badgeType = BadgeType.warning;

    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.adminEquipmentDetails,
        arguments: item,
      ),
      borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
          border: Border.all(color: AppColors.outlineVariant),
          boxShadow: const [
            BoxShadow(
              color: Color(0x08124A91),
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: TextStyles.titleLg),
                      Text(item.equipmentCode, style: TextStyles.monoSm),
                    ],
                  ),
                ),
                StatusBadge(label: item.status, type: badgeType),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '${item.customerName} • ${item.siteName}',
              style: TextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Next: ${item.nextInspectionDate ?? "Unscheduled"}',
                  style: TextStyles.bodySm.copyWith(
                    color: item.status == 'Critical' ? AppColors.error : AppColors.outline,
                    fontWeight: item.status == 'Critical' ? FontWeight.w600 : FontWeight.normal,
                  ),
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
