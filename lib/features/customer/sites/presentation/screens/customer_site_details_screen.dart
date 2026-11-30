import 'package:flutter/material.dart';

import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/features/admin/sites/domain/entities/site_entity.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class CustomerSiteDetailsScreen extends StatelessWidget {
  final SiteEntity? site;

  const CustomerSiteDetailsScreen({super.key, this.site});

  @override
  Widget build(BuildContext context) {
    final routeSite = ModalRoute.of(context)?.settings.arguments as SiteEntity?;
    final currentSite = site ?? routeSite;

    final siteName = currentSite?.name.isNotEmpty == true
        ? currentSite!.name
        : 'Plant Details';
    final addressText = [
      if (currentSite?.address.isNotEmpty == true) currentSite!.address,
      if (currentSite?.state.isNotEmpty == true) currentSite!.state,
    ].join(', ');

    final equipmentCount = currentSite?.totalEquipment ?? 0;
    final isActive = currentSite?.isActive ?? true;

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: CustomAppBar(
        title: 'Plant Details',
        subtitle: siteName,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          siteName,
                          style: TextStyles.titleLg,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      StatusBadge(
                        label: isActive ? 'Operational' : 'Inactive',
                        type: isActive ? BadgeType.success : BadgeType.neutral,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    addressText.isNotEmpty
                        ? addressText
                        : 'No detailed address recorded.',
                    style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                  ),
                  const SizedBox(height: 14),
                  const Divider(height: 1),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(
                        Icons.precision_manufacturing,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$equipmentCount Registered Production Units',
                        style: TextStyles.bodyMd,
                      ),
                    ],
                  ),
                  if (currentSite?.phone.isNotEmpty == true) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.phone_outlined,
                          size: 18,
                          color: AppColors.outline,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          currentSite!.phone,
                          style: TextStyles.bodySm
                              .copyWith(color: AppColors.outline),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'View Installed Equipment',
              icon: Icons.precision_manufacturing,
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.customerEquipment,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
