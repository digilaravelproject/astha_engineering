import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/utils/date_time_utils.dart';
import 'package:astha_engineering/core/widgets/kpi_card.dart';
import 'package:astha_engineering/core/widgets/section_header.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/features/admin/inspections/domain/entities/inspection_entity.dart';
import 'package:astha_engineering/features/common/notifications/presentation/bloc/notification_bloc.dart';
import 'package:astha_engineering/features/common/auth/presentation/bloc/auth_bloc.dart';
import 'package:astha_engineering/features/common/auth/presentation/widgets/user_avatar_badge.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class OfficerDashboardScreen extends StatelessWidget {
  final VoidCallback? onProfileTap;

  const OfficerDashboardScreen({super.key, this.onProfileTap});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: PreferredSize(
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
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                        ),
                        child: const Icon(Icons.engineering, size: 20, color: AppColors.onPrimary),
                      ),
                      const SizedBox(width: 10),
                      BlocBuilder<AuthBloc, AuthState>(
                        builder: (context, authState) {
                          final user = authState is AuthAuthenticatedState
                              ? authState.user
                              : context.read<AuthBloc>().currentUser;
                          final officerName = (user?.name != null && user!.name.trim().isNotEmpty)
                              ? user.name.trim()
                              : 'Inspection Officer';
                          final employeeId = (user?.employeeCode != null && user!.employeeCode!.trim().isNotEmpty)
                              ? user.employeeCode!.trim()
                              : 'AE-OFF';

                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(officerName, style: TextStyles.titleLg),
                              Text('$employeeId • Field Online',
                                  style: TextStyles.monoSm
                                      .copyWith(color: AppColors.success)),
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
                        onTap: onProfileTap ??
                            () => Navigator.pushNamed(context, AppRoutes.officerProfile),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quick Start Hero Banner
            Container(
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
                          style: TextStyles.bodySm.copyWith(color: AppColors.primaryContainer),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '3 Visits Scheduled Today',
                          style: TextStyles.headlineSm.copyWith(color: AppColors.onPrimary, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () {
                      const sampleInspection = InspectionEntity(
                        id: 'AE-INSP-2026-892',
                        inspectionCode: 'AE-INSP-2026-892',
                        equipmentId: 'AE-TC-1041',
                        equipmentName: 'Tower Crane / Luffing Crane (Potain MC 205 B)',
                        equipmentTypeId: 'TOWER_CRANE_LUFFING_CRANE',
                        siteId: 'SITE-01',
                        siteName: 'Jamshedpur Plant B • Bay 2 (Gate 4)',
                        customerId: 'CUST-01',
                        customerName: 'Tata Steel Systems Pvt. Ltd.',
                        officerId: 'OFF-01',
                        officerName: 'Vikram Sharma',
                        scheduledDate: 'Today, 10:00 AM',
                        status: 'Pending',
                        condition: 'Operational',
                        customerRepName: 'Praveen Mehta (EHS Safety Head)',
                        customerRepPhone: '+91 98765 43210',
                      );
                      Navigator.pushNamed(
                        context,
                        AppRoutes.officerStartInspection,
                        arguments: sampleInspection,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.primary,
                      elevation: 0,
                      minimumSize: const Size(90, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusSm)),
                    ),
                    icon: const Icon(Icons.play_arrow, size: 18),
                    label: Text('Quick Start', style: TextStyles.labelMd.copyWith(color: AppColors.primary)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Resume Incomplete Draft Banner
            InkWell(
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.officerChecklist,
                arguments: 'TOWER_CRANE_LUFFING_CRANE',
              ),
              borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.warningContainer,
                  borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                  border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.warning,
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      ),
                      child: const Icon(Icons.edit_note, size: 24, color: AppColors.onWarning),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Resume Draft • INSP-892', style: TextStyles.titleMd.copyWith(color: AppColors.onWarningContainer)),
                          Text('Tower Crane MC 205 B • Autosaved 4m ago', style: TextStyles.bodySm.copyWith(color: AppColors.onWarningContainer)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, size: 20, color: AppColors.warning),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 4-Card KPI Grid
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
                  count: '3',
                  subtitle: 'Next at 10:00 AM',
                  icon: Icons.today,
                  subtitleColor: AppColors.secondary,
                  onTap: () => Navigator.pushNamed(context, AppRoutes.officerTodaysInspections),
                ),
                KpiCard(
                  title: 'Pending',
                  count: '5',
                  subtitle: '1 offline draft',
                  icon: Icons.pending_actions,
                  iconColor: AppColors.warning,
                  onTap: () => Navigator.pushNamed(context, AppRoutes.officerPendingInspections),
                ),
                KpiCard(
                  title: 'Completed',
                  count: '14',
                  subtitle: 'This month',
                  icon: Icons.task_alt,
                  iconColor: AppColors.success,
                  subtitleColor: AppColors.success,
                  onTap: () => Navigator.pushNamed(context, AppRoutes.officerCompletedInspections),
                ),
                KpiCard(
                  title: 'Upcoming',
                  count: '4',
                  subtitle: 'Next 7 days',
                  icon: Icons.calendar_month,
                  onTap: () => Navigator.pushNamed(context, AppRoutes.officerUpcomingInspections),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Field Tools Row
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => Navigator.pushNamed(context, AppRoutes.officerEquipmentList),
                    borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                        border: Border.all(color: AppColors.outlineVariant),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              color: AppColors.secondaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.qr_code_scanner, size: 20, color: AppColors.secondary),
                          ),
                          const SizedBox(width: 10),
                          Text('Scan QR', style: TextStyles.titleMd),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () => Navigator.pushNamed(context, AppRoutes.officerSiteMap),
                    borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                        border: Border.all(color: AppColors.outlineVariant),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              color: AppColors.secondaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.near_me, size: 20, color: AppColors.secondary),
                          ),
                          const SizedBox(width: 10),
                          Text('Site Map', style: TextStyles.titleMd),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Recent Reports Card
            SectionHeader(
              title: 'Recent Reports',
              actionLabel: 'View History',
              onActionTap: () => Navigator.pushNamed(context, AppRoutes.officerHistory),
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: () => Navigator.pushNamed(context, AppRoutes.officerGeneratedReport),
              borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('High-Pressure Steam Boiler', style: TextStyles.titleMd),
                          const SizedBox(height: 2),
                          Text('RPT-2026-881 • 21 Nov 2026', style: TextStyles.monoSm),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const StatusBadge(label: 'Synced', type: BadgeType.success),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
