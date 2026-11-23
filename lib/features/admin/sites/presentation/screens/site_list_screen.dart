import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/routes/app_routes.dart';
import 'package:astha_engineering/features/admin/sites/domain/entities/site_entity.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';

class SiteListScreen extends StatelessWidget {
  final bool isEmbedded;

  const SiteListScreen({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: isEmbedded
          ? null
          : CustomAppBar(
              title: 'Sites',
              actions: [
                IconButton(
                  icon: const Icon(Icons.add_location_alt_outlined, color: AppColors.primary),
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.adminAddSite),
                ),
              ],
            ),
      floatingActionButton: isEmbedded
          ? FloatingActionButton(
              backgroundColor: AppColors.primary,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.adminAddSite),
              child: const Icon(Icons.add, color: AppColors.onPrimary),
            )
          : null,
      body: SafeArea(
        child: BlocBuilder<AdminBloc, AdminState>(
          builder: (context, state) {
            final sites = state is AdminLoadedState ? state.sites : <SiteEntity>[];

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.pageMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isEmbedded) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Plant & Site Directory', style: TextStyles.headlineSm),
                        Text('${sites.length} Active Plants', style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  // Search Bar
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search plant name, customer, city...',
                        hintStyle: TextStyles.bodyMd.copyWith(color: AppColors.outline),
                        prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.outline),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: sites.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final site = sites[index];
                      return _buildSiteCard(context, site);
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

  Widget _buildSiteCard(BuildContext context, SiteEntity site) {
    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.adminSiteDetails,
        arguments: site,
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
                  child: Text(
                    site.name,
                    style: TextStyles.titleLg.copyWith(color: AppColors.onSurface),
                  ),
                ),
                const StatusBadge(label: 'Operational', type: BadgeType.success),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              site.customerName,
              style: TextStyles.bodyMd.copyWith(color: AppColors.primary, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.place_outlined, size: 16, color: AppColors.outline),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${site.address}, ${site.state}',
                    style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${site.totalEquipment} Equipment Units Installed',
                  style: TextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant),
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
