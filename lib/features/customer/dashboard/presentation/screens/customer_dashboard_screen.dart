import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:astha_engineering/core/constants/app_assets.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/error_view_widget.dart';
import 'package:astha_engineering/core/widgets/kpi_card.dart';
import 'package:astha_engineering/core/widgets/section_header.dart';
import 'package:astha_engineering/core/widgets/skeleton_loader.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/features/common/auth/presentation/bloc/auth_bloc.dart';
import 'package:astha_engineering/features/common/auth/presentation/widgets/user_avatar_badge.dart';
import 'package:astha_engineering/features/common/notifications/presentation/bloc/notification_bloc.dart';
import 'package:astha_engineering/features/customer/dashboard/domain/entities/customer_dashboard_entity.dart';
import 'package:astha_engineering/features/customer/dashboard/presentation/bloc/customer_dashboard_bloc.dart';
import 'package:astha_engineering/features/admin/inspections/domain/entities/inspection_entity.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class CustomerDashboardScreen extends StatefulWidget {
  final VoidCallback? onProfileTap;

  const CustomerDashboardScreen({super.key, this.onProfileTap});

  @override
  State<CustomerDashboardScreen> createState() =>
      _CustomerDashboardScreenState();
}

class _CustomerDashboardScreenState extends State<CustomerDashboardScreen> {
  @override
  void initState() {
    super.initState();
    context
        .read<CustomerDashboardBloc>()
        .add(const LoadCustomerDashboardEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CustomerDashboardBloc, CustomerDashboardState>(
      builder: (context, dashState) {
        final counts = dashState is CustomerDashboardLoadedState
            ? dashState.data.counts
            : const CustomerDashboardCountsEntity();
        final upcomingInspections = dashState is CustomerDashboardLoadedState
            ? dashState.data.upcomingInspections
            : const <CustomerUpcomingInspectionItemEntity>[];
        final recentReports = dashState is CustomerDashboardLoadedState
            ? dashState.data.recentReports
            : const <CustomerRecentReportItemEntity>[];

        return Scaffold(
          backgroundColor: AppColors.surfaceContainerLow,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(AppSizes.appBarHeight),
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.outlineVariant,
                    width: 1,
                  ),
                ),
              ),
              child: SafeArea(
                child: Container(
                  height: AppSizes.appBarHeight,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.pageMargin,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Image.asset(
                            AppAssets.logoTransparent,
                            width: 36,
                            height: 36,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(width: 10),
                          BlocBuilder<AuthBloc, AuthState>(
                            builder: (context, authState) {
                              final user = authState is AuthAuthenticatedState
                                  ? authState.user
                                  : context.read<AuthBloc>().currentUser;
                              final customerName = (user?.name != null &&
                                      user!.name.trim().isNotEmpty)
                                  ? user.name.trim()
                                  : ((user?.companyName != null &&
                                          user!.companyName!.trim().isNotEmpty)
                                      ? user.companyName!.trim()
                                      : 'Customer');
                              final subtitle = (user?.companyName != null &&
                                      user!.companyName!.trim().isNotEmpty &&
                                      user.companyName!.trim().toLowerCase() !=
                                          customerName.toLowerCase())
                                  ? '${user.companyName!.trim()} • Portal'
                                  : 'Customer Portal';

                              return Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(customerName, style: TextStyles.titleLg),
                                  Text(
                                    subtitle,
                                    style: TextStyles.bodySm
                                        .copyWith(color: AppColors.outline),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          BlocBuilder<NotificationBloc, NotificationState>(
                            buildWhen: (prev, curr) =>
                                prev.unreadCount != curr.unreadCount,
                            builder: (context, notifState) {
                              final unreadCount = notifState.hasLoadedOnce
                                  ? notifState.unreadCount
                                  : counts.unreadNotifications;
                              final badgeText =
                                  unreadCount > 99 ? '99+' : '$unreadCount';
                              return Stack(
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.notifications_none,
                                      size: 24,
                                      color: AppColors.onSurface,
                                    ),
                                    onPressed: () => Navigator.pushNamed(
                                      context,
                                      AppRoutes.customerNotifications,
                                    ),
                                  ),
                                  if (unreadCount > 0)
                                    Positioned(
                                      right: 6,
                                      top: 6,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.error,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          badgeText,
                                          style: TextStyles.labelSm.copyWith(
                                            color: AppColors.onError,
                                            fontSize: 9,
                                            height: 1,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                          const SizedBox(width: 4),
                          UserAvatarBadge(
                            onTap: widget.onProfileTap ??
                                () => Navigator.pushNamed(
                                      context,
                                      AppRoutes.customerProfile,
                                    ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          body: _buildBody(
            context,
            dashState,
            counts,
            upcomingInspections,
            recentReports,
          ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    CustomerDashboardState dashState,
    CustomerDashboardCountsEntity counts,
    List<CustomerUpcomingInspectionItemEntity> upcomingInspections,
    List<CustomerRecentReportItemEntity> recentReports,
  ) {
    if (dashState is CustomerDashboardLoadingState) {
      return const SkeletonDashboardLoader();
    }

    if (dashState is CustomerDashboardErrorState) {
      return ErrorViewWidget(
        message: dashState.message,
        onRetry: () => context
            .read<CustomerDashboardBloc>()
            .add(const LoadCustomerDashboardEvent()),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        final completer = Completer<void>();
        context.read<CustomerDashboardBloc>().add(
              LoadCustomerDashboardEvent(
                refresh: true,
                completer: completer,
              ),
            );
        await completer.future.timeout(
          const Duration(seconds: 15),
          onTimeout: () {},
        );
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 2. 4 KPI Cards
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.35,
              children: [
                KpiCard(
                  title: 'Total Sites',
                  count: '${counts.totalSites}',
                  subtitle: '${counts.activeSites} active plants',
                  icon: Icons.factory_outlined,
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.customerSites),
                ),
                KpiCard(
                  title: 'Total Equipment',
                  count: '${counts.totalEquipment}',
                  subtitle: 'Registered assets',
                  icon: Icons.precision_manufacturing,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.customerEquipment,
                    arguments: const {
                      'condition': 'operational',
                      'title': 'Operational Equipment',
                    },
                  ),
                ),
                KpiCard(
                  title: 'Operational',
                  count: '${counts.operationalEquipment}',
                  subtitle: counts.totalEquipment > 0
                      ? '${((counts.operationalEquipment / counts.totalEquipment) * 100).round()}% compliant'
                      : 'Compliant assets',
                  icon: Icons.check_circle_outline,
                  iconColor: AppColors.success,
                  subtitleColor: AppColors.success,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.customerEquipment,
                    arguments: const {
                      'condition': 'operational',
                      'title': 'Operational Equipment',
                    },
                  ),
                ),
                KpiCard(
                  title: 'Maintenance',
                  count: '${counts.maintenanceEquipment}',
                  subtitle: counts.maintenanceEquipment > 0
                      ? 'Action due soon'
                      : 'No issues pending',
                  icon: Icons.build_circle_outlined,
                  iconColor: counts.maintenanceEquipment > 0
                      ? AppColors.warning
                      : AppColors.outline,
                  subtitleColor: counts.maintenanceEquipment > 0
                      ? AppColors.warning
                      : AppColors.outline,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.customerEquipment,
                    arguments: const {
                      'condition': 'maintenance',
                      'title': 'Maintenance Equipment',
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 3. Upcoming Inspections
            const SectionHeader(
              title: 'Upcoming Inspections',
            ),
            const SizedBox(height: 10),
            if (upcomingInspections.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius:
                      BorderRadius.circular(AppSizes.radiusDefault),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: Text(
                  'No upcoming inspections scheduled.',
                  style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                ),
              )
            else
              ...upcomingInspections.take(3).map(
                    (inspection) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.customerInspectionDetails,
                          arguments: inspection,
                        ),
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusDefault),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusDefault),
                            border:
                                Border.all(color: AppColors.outlineVariant),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(inspection.title,
                                      style: TextStyles.titleMd),
                                  const SizedBox(height: 2),
                                  Text(
                                    inspection.subtitle,
                                    style: TextStyles.bodySm
                                        .copyWith(color: AppColors.outline),
                                  ),
                                ],
                              ),
                              StatusBadge(
                                label: inspection.status,
                                type: BadgeType.info,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
            const SizedBox(height: 20),

            // 4. Recent Reports
            SectionHeader(
              title: 'Recent Reports',
              actionLabel: 'All Reports',
              onActionTap: () =>
                  Navigator.pushNamed(context, AppRoutes.customerReports),
            ),
            const SizedBox(height: 10),
            if (recentReports.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius:
                      BorderRadius.circular(AppSizes.radiusDefault),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: Text(
                  'No recent inspection reports available.',
                  style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                ),
              )
            else
              ...recentReports.take(3).map(
                    (report) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        onTap: () {
                          final raw = report.raw ?? const <String, dynamic>{};
                          final eqMap = raw['equipment'] is Map
                              ? raw['equipment'] as Map
                              : null;
                          final siteMap =
                              raw['site'] is Map ? raw['site'] as Map : null;
                          Navigator.pushNamed(
                            context,
                            AppRoutes.officerGeneratedReport,
                            arguments: InspectionEntity(
                              id: report.id,
                              inspectionCode:
                                  raw['inspection_number']?.toString() ??
                                      report.title,
                              equipmentId:
                                  raw['equipment_id']?.toString() ?? '',
                              equipmentName: eqMap?['name']?.toString() ??
                                  report.title,
                              siteId: raw['site_id']?.toString() ?? '',
                              siteName: siteMap?['site_name']?.toString() ?? '',
                              customerId: '',
                              customerName: '',
                              officerId: '',
                              officerName: '',
                              scheduledDate: report.subtitle,
                              status: raw['status']?.toString() ?? 'completed',
                              condition: raw['condition_status']?.toString() ??
                                  'Operational',
                            ),
                          );
                        },
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusDefault),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusDefault),
                            border:
                                Border.all(color: AppColors.outlineVariant),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    (report.raw?['inspection_number'] ??
                                            report.title)
                                        .toString(),
                                    style: TextStyles.monoSm,
                                  ),
                                  const StatusBadge(
                                    label: 'Completed',
                                    type: BadgeType.success,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                (report.raw?['equipment'] is Map
                                        ? (report.raw!['equipment']
                                                as Map)['name'] ??
                                            report.title
                                        : report.title)
                                    .toString(),
                                style: TextStyles.titleMd,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                report.subtitle,
                                style: TextStyles.bodySm
                                    .copyWith(color: AppColors.outline),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Completed: ${report.raw?['completed_at']?.toString().split('T').first ?? ''}',
                                    style: TextStyles.labelSm
                                        .copyWith(color: AppColors.primary),
                                  ),
                                  const Icon(
                                    Icons.picture_as_pdf_outlined,
                                    size: 20,
                                    color: AppColors.primary,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

}
