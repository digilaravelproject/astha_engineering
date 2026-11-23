import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/routes/app_routes.dart';
import 'package:astha_engineering/features/admin/officers/domain/entities/officer_entity.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';

class InspectionOfficerListScreen extends StatelessWidget {
  const InspectionOfficerListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: CustomAppBar(
        title: 'Inspection Officers',
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt, color: AppColors.primary),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.adminAddOfficer),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<AdminBloc, AdminState>(
          builder: (context, state) {
            final officers = state is AdminLoadedState ? state.officers : <OfficerEntity>[];

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.pageMargin),
              child: Column(
                children: [
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: officers.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final officer = officers[index];
                      return _buildOfficerCard(context, officer);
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

  Widget _buildOfficerCard(BuildContext context, OfficerEntity officer) {
    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.adminOfficerDetails,
        arguments: officer,
      ),
      borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.secondaryContainer,
              child: Text(
                officer.name.substring(0, 2).toUpperCase(),
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(officer.name, style: TextStyles.titleMd),
                      const StatusBadge(label: 'Active', type: BadgeType.success),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(officer.officerCode, style: TextStyles.monoSm),
                  const SizedBox(height: 6),
                  Text(
                    '${officer.activeInspectionsCount} Active Visits • ${officer.completedCount} Completed',
                    style: TextStyles.bodySm.copyWith(color: AppColors.outline),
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
