import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:astha_engineering/core/constants/app_assets.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/utils/date_time_utils.dart';
import 'package:astha_engineering/core/widgets/error_view_widget.dart';
import 'package:astha_engineering/core/widgets/kpi_card.dart';
import 'package:astha_engineering/core/widgets/section_header.dart';
import 'package:astha_engineering/core/widgets/skeleton_loader.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/features/common/auth/presentation/bloc/auth_bloc.dart';
import 'package:astha_engineering/features/common/auth/presentation/widgets/user_avatar_badge.dart';
import 'package:astha_engineering/features/common/notifications/presentation/bloc/notification_bloc.dart';
import 'package:astha_engineering/features/inspection_officer/dashboard/domain/entities/officer_dashboard_entity.dart';
import 'package:astha_engineering/features/inspection_officer/dashboard/presentation/bloc/officer_dashboard_bloc.dart';
import 'package:astha_engineering/features/admin/inspections/domain/entities/inspection_entity.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class OfficerDashboardScreen extends StatefulWidget {
  final VoidCallback? onProfileTap;

  const OfficerDashboardScreen({super.key, this.onProfileTap});

  @override
  State<OfficerDashboardScreen> createState() => _OfficerDashboardScreenState();
}

class _OfficerDashboardScreenState extends State<OfficerDashboardScreen> {
  @override
  void initState() {
    super.initState();
    context
        .read<OfficerDashboardBloc>()
        .add(const LoadOfficerDashboardEvent());
  }

  Future<void> _onRefresh() async {
    final completer = Completer<void>();
    context.read<OfficerDashboardBloc>().add(
          LoadOfficerDashboardEvent(refresh: true, completer: completer),
        );
    await completer.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(AppSizes.appBarHeight),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(
              bottom: BorderSide(color: AppColors.outlineVariant, width: 1),
            ),
          ),
          child: SafeArea(
            child: Container(
              height: AppSizes.appBarHeight,
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSizes.pageMargin),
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
                          final officerName = (user?.name != null &&
                                  user!.name.trim().isNotEmpty)
                              ? user.name.trim()
                              : 'Inspection Officer';
                          final employeeId = (user?.employeeCode != null &&
                                  user!.employeeCode!.trim().isNotEmpty)
                              ? user.employeeCode!.trim()
                              : 'AE-OFF';

                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(officerName, style: TextStyles.titleLg),
                              Text(
                                '$employeeId • Field Online',
                                style: TextStyles.monoSm
                                    .copyWith(color: AppColors.success),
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
                          final unreadCount = notifState.unreadCount;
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
                                  AppRoutes.officerNotifications,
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
                                      borderRadius: BorderRadius.circular(10),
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
                                context, AppRoutes.officerProfile),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: BlocBuilder<OfficerDashboardBloc, OfficerDashboardState>(
        builder: (context, state) {
          if (state is OfficerDashboardLoadingState) {
            return const SkeletonDashboardLoader();
          }

          if (state is OfficerDashboardErrorState) {
            return ErrorViewWidget(
              message: state.message,
              onRetry: () => context
                  .read<OfficerDashboardBloc>()
                  .add(const LoadOfficerDashboardEvent()),
            );
          }

          final data = state is OfficerDashboardLoadedState
              ? state.data
              : const OfficerDashboardDataEntity();
          final counts = data.counts;

          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSizes.pageMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Quick Start Hero Banner
                  _buildHeroBanner(context, counts, data.nextVisit),
                  const SizedBox(height: 14),

                  // 2. Next Visit / Draft Banner (if available)
                  if (data.nextVisit != null) ...[
                    _buildNextVisitBanner(context, data.nextVisit!),
                    const SizedBox(height: 16),
                  ],

                  // 3. 4-Card KPI Grid
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.35,
                    children: [
                      KpiCard(
                        title: "Today's Visits",
                        count: '${counts.todaysVisits}',
                        subtitle: counts.todaysVisits > 0
                            ? (data.nextVisit != null
                                ? 'Next at ${data.nextVisit!.scheduledTime}'
                                : '${counts.todaysVisits} scheduled')
                            : 'No visits today',
                        icon: Icons.today,
                        subtitleColor: counts.todaysVisits > 0
                            ? AppColors.secondary
                            : AppColors.outline,
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.officerTodaysInspections,
                        ),
                      ),
                      KpiCard(
                        title: 'In Progress',
                        count: '${counts.inProgress}',
                        subtitle: counts.inProgress > 0
                            ? 'Active inspections'
                            : 'None in progress',
                        icon: Icons.timelapse_outlined,
                        iconColor: AppColors.primary,
                        subtitleColor: counts.inProgress > 0
                            ? AppColors.primary
                            : AppColors.outline,
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.officerPendingInspections,
                          arguments: 'in_progress',
                        ),
                      ),
                      KpiCard(
                        title: 'Pending',
                        count: '${counts.pending}',
                        subtitle: counts.pendingInspections > 0
                            ? '${counts.pendingInspections} inspections'
                            : (counts.pending > 0
                                ? 'Tasks pending'
                                : 'All clear'),
                        icon: Icons.pending_actions,
                        iconColor: counts.pending > 0
                            ? AppColors.warning
                            : AppColors.outline,
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.officerPendingInspections,
                          arguments: 'pending',
                        ),
                      ),
                      KpiCard(
                        title: 'Completed',
                        count: '${counts.completedThisMonth}',
                        subtitle: counts.completedToday > 0
                            ? '${counts.completedToday} today'
                            : 'This month',
                        icon: Icons.task_alt,
                        iconColor: AppColors.success,
                        subtitleColor: AppColors.success,
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.officerCompletedInspections,
                        ),
                      ),
                      KpiCard(
                        title: 'Upcoming',
                        count: '${counts.upcomingNext7Days}',
                        subtitle: 'Next 7 days',
                        icon: Icons.calendar_month,
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.officerUpcomingInspections,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 4. Field Tools Row

                  // 5. Recent Reports Section
                  SectionHeader(
                    title: 'Recent Reports',
                    actionLabel: 'View History',
                    onActionTap: () =>
                        Navigator.pushNamed(context, AppRoutes.officerHistory),
                  ),
                  const SizedBox(height: 10),
                  if (data.recentReports.isNotEmpty)
                    ...data.recentReports.map(
                      (report) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.officerGeneratedReport,
                            arguments: InspectionEntity(
                              id: report.id,
                              inspectionCode: report.reportCode,
                              equipmentId: '',
                              equipmentName: report.title,
                              siteId: '',
                              siteName: report.subtitle,
                              customerId: '',
                              customerName: '',
                              officerId: '',
                              officerName: '',
                              scheduledDate: report.date,
                              status: report.status,
                              condition: 'Operational',
                            ),
                          ),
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
                                    Text(report.reportCode,
                                        style: TextStyles.monoSm),
                                    const StatusBadge(
                                      label: 'Completed',
                                      type: BadgeType.success,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(report.title, style: TextStyles.titleMd),
                                if (report.subtitle.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    report.subtitle,
                                    style: TextStyles.bodySm
                                        .copyWith(color: AppColors.outline),
                                  ),
                                ],
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Completed: ${report.date}',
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
                    )
                  else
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
                        style:
                            TextStyles.bodySm.copyWith(color: AppColors.outline),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeroBanner(
    BuildContext context,
    OfficerDashboardCountsEntity counts,
    OfficerDashboardNextVisitEntity? nextVisit,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateTimeUtils.formatFullDate(DateTime.now()),
                  style: TextStyles.bodySm
                      .copyWith(color: AppColors.primaryContainer),
                ),
                const SizedBox(height: 2),
                Text(
                  '${counts.todaysVisits} Visits Scheduled Today',
                  style: TextStyles.headlineSm.copyWith(
                    color: AppColors.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (counts.pending > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${counts.pending} Pending Inspection${counts.pending == 1 ? '' : 's'}',
                    style: TextStyles.bodySm.copyWith(
                      color: AppColors.primaryContainer,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.officerTodaysInspections,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.primary,
              elevation: 0,
              minimumSize: const Size(90, 36),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              ),
            ),
            icon: const Icon(Icons.play_arrow, size: 18),
            label: Text(
              'Quick Start',
              style: TextStyles.labelMd.copyWith(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextVisitBanner(
    BuildContext context,
    OfficerDashboardNextVisitEntity nextVisit,
  ) {
    return InkWell(
      onTap: () {
        if (nextVisit.id.isEmpty) return;
        final entity = InspectionEntity(
          id: nextVisit.id,
          inspectionCode: 'AE-INSP-${nextVisit.id}',
          equipmentId: '',
          equipmentName: nextVisit.title,
          siteId: '',
          siteName: nextVisit.siteName,
          customerId: '',
          customerName: '',
          officerId: '',
          officerName: '',
          scheduledDate: nextVisit.scheduledTime,
          status: nextVisit.status,
          condition: 'Operational',
        );
        Navigator.pushNamed(
          context,
          AppRoutes.officerStartInspection,
          arguments: entity,
        );
      },
      borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.secondaryContainer,
          borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
          border: Border.all(color: AppColors.secondary.withValues(alpha: 0.3)),
        ),
        child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            ),
            child: const Icon(
              Icons.schedule,
              size: 24,
              color: AppColors.onSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Next Visit: ${nextVisit.title}',
                  style: TextStyles.titleMd,
                ),
                Text(
                  '${nextVisit.siteName} • ${nextVisit.scheduledTime}',
                  style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                ),
              ],
            ),
          ),
          StatusBadge(
            label: nextVisit.status
                .replaceAll('_', ' ')
                .split(' ')
                .map((w) => w.isEmpty
                    ? w
                    : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
                .join(' '),
            type: nextVisit.status.toLowerCase() == 'completed'
                ? BadgeType.success
                : nextVisit.status.toLowerCase() == 'in_progress'
                    ? BadgeType.info
                    : BadgeType.warning,
          ),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right, size: 20, color: AppColors.secondary),
        ],
      ),
      ),
    );
  }

}
