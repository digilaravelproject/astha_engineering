import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_assets.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/utils/date_time_utils.dart';
import 'package:astha_engineering/core/widgets/custom_loader.dart';
import 'package:astha_engineering/core/widgets/kpi_card.dart';
import 'package:astha_engineering/core/widgets/section_header.dart';
import 'package:astha_engineering/routes/app_routes.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';
import 'package:astha_engineering/features/common/notifications/presentation/bloc/notification_bloc.dart';
import 'package:astha_engineering/features/common/notifications/presentation/widgets/notification_widgets.dart';
import 'package:astha_engineering/features/common/auth/presentation/widgets/user_avatar_badge.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminBloc, AdminState>(
      builder: (context, state) {
        if (state is AdminLoadingState) {
          return const Scaffold(body: CustomLoader(message: 'Loading operations overview...'));
        }

        if (state is! AdminLoadedState) {
          return const Scaffold(body: Center(child: Text('Failed to load dashboard')));
        }

        return Scaffold(
          backgroundColor: AppColors.surfaceContainerLow,
          appBar: _buildTopAppBar(context, state),
          body: RefreshIndicator(
            onRefresh: () async {
              final completer = Completer<void>();
              context.read<AdminBloc>().add(
                    LoadAdminDashboardEvent(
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
                // 1. Operations Overview Banner
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateTimeUtils.formatFullDate(DateTime.now()),
                            style: TextStyles.bodySm.copyWith(color: AppColors.primaryContainer),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Operations Overview',
                            style: TextStyles.headlineSm.copyWith(
                              color: AppColors.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: () => Navigator.pushNamed(context, AppRoutes.adminAssignInspection),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.surface,
                          foregroundColor: AppColors.primary,
                          elevation: 0,
                          minimumSize: const Size(90, 36),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                          ),
                        ),
                        icon: const Icon(Icons.add_task, size: 16),
                        label: Text('Assign', style: TextStyles.labelMd.copyWith(color: AppColors.primary)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 2. 6-Item KPI Grid
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.35,
                  children: [
                    KpiCard(
                      title: 'Total Customers',
                      count: '${state.counts?.totalCustomers ?? state.customers.length}',
                      subtitle: '+${state.counts?.totalCustomers ?? state.customers.length} this month',
                      icon: Icons.apartment,
                      subtitleColor: AppColors.success,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.adminCustomers),
                    ),
                    KpiCard(
                      title: 'Active Sites',
                      count: '${state.counts?.activeSites ?? state.sites.length}',
                      subtitle: state.counts != null
                          ? 'Total: ${state.counts!.totalSites} sites'
                          : 'Across 6 states',
                      icon: Icons.location_city,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.adminSites),
                    ),
                    KpiCard(
                      title: 'Equipment',
                      count: '${state.counts?.totalEquipment ?? state.equipment.length}',
                      subtitle: state.counts != null
                          ? '${state.counts!.equipmentAudited} audited'
                          : '92% operational',
                      icon: Icons.precision_manufacturing,
                      iconColor: AppColors.primary,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.adminEquipment),
                    ),
                    KpiCard(
                      title: 'Officers',
                      count: '${state.counts?.fieldEngineers ?? state.officers.length}',
                      subtitle: state.counts != null
                          ? '${state.counts!.fieldEngineers} active today'
                          : '10 active today',
                      icon: Icons.badge_outlined,
                      iconColor: AppColors.primary,
                      subtitleColor: AppColors.success,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.adminOfficers),
                    ),
                    KpiCard(
                      title: 'Pending',
                      count: '${state.counts?.inspections ?? state.inspections.where((i) => i.status == "Pending").length}',
                      subtitle: state.counts != null
                          ? '${state.counts!.renewalsPending} renewals due'
                          : '5 due this week',
                      icon: Icons.pending_actions,
                      iconColor: AppColors.warning,
                      backgroundColor: AppColors.warningContainer.withValues(alpha: 0.6),
                      subtitleColor: AppColors.warning,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.adminPendingInspections),
                    ),
                    KpiCard(
                      title: 'Completed',
                      count: '${state.counts?.totalCertificates ?? 142}',
                      subtitle: '96% on-time rate',
                      icon: Icons.task_alt,
                      iconColor: AppColors.success,
                      backgroundColor: AppColors.successContainer.withValues(alpha: 0.6),
                      subtitleColor: AppColors.success,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.adminCompletedInspections),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 3. Critical Equipment Alert Strip
                InkWell(
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.adminEquipment,
                    arguments: 'critical',
                  ),
                  borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.errorContainer,
                      borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                      border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                          ),
                          child: const Icon(Icons.warning_amber_rounded, size: 22, color: AppColors.onError),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '5 Critical Equipment Alerts',
                                style: TextStyles.titleMd.copyWith(
                                  color: AppColors.onErrorContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Immediate maintenance inspection required',
                                style: TextStyles.bodySm.copyWith(color: AppColors.onErrorContainer),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, size: 20, color: AppColors.error),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 4. Quick Actions Row
                const SectionHeader(title: 'Quick Actions'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildQuickAction(
                      context,
                      icon: Icons.assignment_add,
                      label: 'Assign',
                      route: AppRoutes.adminAssignInspection,
                    ),
                    const SizedBox(width: 8),
                    _buildQuickAction(
                      context,
                      icon: Icons.domain_add,
                      label: 'Customer',
                      route: AppRoutes.adminAddCustomer,
                    ),
                    const SizedBox(width: 8),
                    _buildQuickAction(
                      context,
                      icon: Icons.add_box,
                      label: 'Equipment',
                      route: AppRoutes.adminAddEquipment,
                    ),
                    const SizedBox(width: 8),
                    _buildQuickAction(
                      context,
                      icon: Icons.description_outlined,
                      label: 'Reports',
                      route: AppRoutes.adminReports,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 5. Inspection Status Donut Chart Card
                Builder(
                  builder: (context) {
                    final hasCounts = state.counts != null;
                    final completed = hasCounts
                        ? state.counts!.totalCertificates
                        : 142;
                    final inProgress = hasCounts
                        ? state.counts!.activeSites
                        : 12;
                    final pending = hasCounts
                        ? state.counts!.inspections
                        : 19;
                    final overdue = hasCounts
                        ? state.counts!.renewalsPending
                        : 5;
                    final total = completed + inProgress + pending + overdue;

                    final completedPct =
                        total > 0 ? ((completed / total) * 100).round() : 0;
                    final inProgressPct =
                        total > 0 ? ((inProgress / total) * 100).round() : 0;
                    final pendingPct =
                        total > 0 ? ((pending / total) * 100).round() : 0;
                    final overduePct = total > 0
                        ? (100 - completedPct - inProgressPct - pendingPct)
                            .clamp(0, 100)
                        : 0;

                    final completedSweep =
                        total > 0 ? (completed / total) : 0.0;
                    final inProgressSweep =
                        total > 0 ? (inProgress / total) : 0.0;
                    final pendingSweep =
                        total > 0 ? (pending / total) : 0.0;
                    final overdueSweep =
                        total > 0 ? (overdue / total) : 0.0;

                    return InkWell(
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.adminInspections,
                      ),
                      borderRadius:
                          BorderRadius.circular(AppSizes.radiusDefault),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusDefault),
                        border: Border.all(color: AppColors.outlineVariant),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Inspection Status',
                                  style: TextStyles.titleLg),
                              Text(
                                DateTimeUtils.formatMonthYear(DateTime.now()),
                                style: TextStyles.bodySm
                                    .copyWith(color: AppColors.outline),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              SizedBox(
                                width: 90,
                                height: 90,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    CustomPaint(
                                      size: const Size(90, 90),
                                      painter: _DonutChartPainter(
                                        completedSweep: completedSweep,
                                        inProgressSweep: inProgressSweep,
                                        pendingSweep: pendingSweep,
                                        overdueSweep: overdueSweep,
                                      ),
                                    ),
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '$total',
                                          style: TextStyles.titleLg.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.onSurface,
                                          ),
                                        ),
                                        Text(
                                          'Total',
                                          style: TextStyles.labelSm
                                              .copyWith(color: AppColors.outline),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: Column(
                                  children: [
                                    _buildStatusRow(
                                      label: 'Completed',
                                      count: '$completed ($completedPct%)',
                                      color: AppColors.success,
                                    ),
                                    const SizedBox(height: 8),
                                    _buildStatusRow(
                                      label: 'In Progress',
                                      count: '$inProgress ($inProgressPct%)',
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(height: 8),
                                    _buildStatusRow(
                                      label: 'Pending',
                                      count: '$pending ($pendingPct%)',
                                      color: AppColors.warning,
                                    ),
                                    const SizedBox(height: 8),
                                    _buildStatusRow(
                                      label: 'Overdue',
                                      count: '$overdue ($overduePct%)',
                                      color: AppColors.error,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    );
                  },
                ),
                const SizedBox(height: 20),

                // 6. Recent Activity List
                SectionHeader(
                  title: 'Recent Activity',
                  actionLabel: 'View All',
                  onActionTap: () => Navigator.pushNamed(context, AppRoutes.adminNotifications),
                ),
                const SizedBox(height: 10),
                BlocBuilder<NotificationBloc, NotificationState>(
                  builder: (context, notifState) {
                    final recentItems = (state.recentFeed.isNotEmpty
                            ? state.recentFeed
                            : (notifState.hasLoadedOnce
                                ? notifState.notifications
                                : state.notifications))
                        .take(5)
                        .toList();

                    if (recentItems.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusDefault),
                          border: Border.all(color: AppColors.outlineVariant),
                        ),
                        child: Text(
                          'No recent notifications yet.',
                          style: TextStyles.bodySm.copyWith(
                            color: AppColors.outline,
                          ),
                        ),
                      );
                    }

                    return Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusDefault),
                        border: Border.all(color: AppColors.outlineVariant),
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: recentItems.length,
                        separatorBuilder: (context, index) =>
                            const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final item = recentItems[index];
                          final visual =
                              NotificationVisualStyle.fromNotification(item);
                          return ListTile(
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.adminNotificationDetails,
                              arguments: item,
                            ),
                            leading: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: visual.containerColor,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                visual.icon,
                                size: 20,
                                color: visual.iconColor,
                              ),
                            ),
                            title: Text(
                              item.title,
                              style: TextStyles.titleMd.copyWith(
                                fontWeight: item.isRead
                                    ? FontWeight.w600
                                    : FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              item.description,
                              style: TextStyles.bodySm
                                  .copyWith(color: AppColors.outline),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: Text(
                              item.timeAgo,
                              style: TextStyles.labelSm
                                  .copyWith(color: AppColors.outline),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        );
      },
    );
  }

  PreferredSizeWidget _buildTopAppBar(BuildContext context, AdminLoadedState state) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(AppSizes.appBarHeight),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(bottom: BorderSide(color: AppColors.outlineVariant, width: 1)),
        ),
        child: SafeArea(
          child: Container(
            height: AppSizes.appBarHeight,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.pageMargin),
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
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Astha Engineering', style: TextStyles.titleLg),
                        Text('Admin Dashboard', style: TextStyles.labelSm.copyWith(color: AppColors.outline)),
                      ],
                    ),
                  ],
                ),
                Row(
                  children: [
                    BlocBuilder<NotificationBloc, NotificationState>(
                      buildWhen: (prev, curr) =>
                          prev.unreadCount != curr.unreadCount ||
                          prev.status != curr.status,
                      builder: (context, notifState) {
                        final unreadCount = notifState.hasLoadedOnce
                            ? notifState.unreadCount
                            : state.unreadNotificationsCount;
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
                                AppRoutes.adminNotifications,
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
                      onTap: () => Navigator.pushNamed(context, AppRoutes.adminProfile),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String route,
  }) {
    return Expanded(
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: AppColors.secondary),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyles.labelSm.copyWith(color: AppColors.onSurface),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusRow({
    required String label,
    required String count,
    required Color color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Text(label, style: TextStyles.bodySm.copyWith(color: AppColors.onSurface)),
          ],
        ),
        Text(count, style: TextStyles.labelSm.copyWith(color: AppColors.onSurface)),
      ],
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final double completedSweep;
  final double inProgressSweep;
  final double pendingSweep;
  final double overdueSweep;

  const _DonutChartPainter({
    this.completedSweep = 0.75,
    this.inProgressSweep = 0.10,
    this.pendingSweep = 0.11,
    this.overdueSweep = 0.04,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const radius = 38.0;
    const strokeWidth = 12.0;

    final bgPaint = Paint()
      ..color = AppColors.surfaceDim
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, bgPaint);

    if (completedSweep <= 0 &&
        inProgressSweep <= 0 &&
        pendingSweep <= 0 &&
        overdueSweep <= 0) {
      return;
    }

    final greenPaint = Paint()
      ..color = AppColors.success
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    final bluePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    final orangePaint = Paint()
      ..color = AppColors.warning
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    final redPaint = Paint()
      ..color = AppColors.error
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    const rect = Rect.fromLTWH(7, 7, 76, 76);

    double startAngle = -math.pi / 2;
    if (completedSweep > 0) {
      final sweepAngle = 2 * math.pi * completedSweep;
      canvas.drawArc(rect, startAngle, sweepAngle, false, greenPaint);
      startAngle += sweepAngle;
    }
    if (inProgressSweep > 0) {
      final sweepAngle = 2 * math.pi * inProgressSweep;
      canvas.drawArc(rect, startAngle, sweepAngle, false, bluePaint);
      startAngle += sweepAngle;
    }
    if (pendingSweep > 0) {
      final sweepAngle = 2 * math.pi * pendingSweep;
      canvas.drawArc(rect, startAngle, sweepAngle, false, orangePaint);
      startAngle += sweepAngle;
    }
    if (overdueSweep > 0) {
      final sweepAngle = 2 * math.pi * overdueSweep;
      canvas.drawArc(rect, startAngle, sweepAngle, false, redPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) =>
      oldDelegate.completedSweep != completedSweep ||
      oldDelegate.inProgressSweep != inProgressSweep ||
      oldDelegate.pendingSweep != pendingSweep ||
      oldDelegate.overdueSweep != overdueSweep;
}
