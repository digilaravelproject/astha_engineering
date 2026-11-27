import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/empty_state_widget.dart';
import 'package:astha_engineering/core/widgets/error_view_widget.dart';
import 'package:astha_engineering/core/widgets/pagination_footer.dart';
import 'package:astha_engineering/core/widgets/skeleton_loader.dart';
import '../../domain/entities/notification_entity.dart';
import '../bloc/notification_bloc.dart';
import '../widgets/notification_widgets.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

typedef AdminNotificationsScreen = NotificationsScreen;

class _NotificationsScreenState extends State<NotificationsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<NotificationBloc>().add(const LoadNotificationsEvent());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    if (_scrollController.offset >= maxScroll - 200) {
      context.read<NotificationBloc>().add(const LoadMoreNotificationsEvent());
    }
  }

  Future<void> _onRefresh() async {
    final completer = Completer<void>();
    context.read<NotificationBloc>().add(
          LoadNotificationsEvent(refresh: true, completer: completer),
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
      appBar: CustomAppBar(
        title: 'Notifications & Alerts',
        actions: [
          BlocBuilder<NotificationBloc, NotificationState>(
            buildWhen: (prev, curr) =>
                prev.unreadCount != curr.unreadCount ||
                prev.isSubmitting != curr.isSubmitting ||
                prev.actionType != curr.actionType,
            builder: (context, state) {
              final isMarkingAll = state.isSubmitting &&
                  state.actionType == NotificationActionType.markAllRead;
              final canMarkAll = !isMarkingAll && state.unreadCount > 0;
              return IconButton(
                tooltip: 'Mark all as read',
                icon: isMarkingAll
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        Icons.done_all,
                        color: canMarkAll
                            ? AppColors.primary
                            : AppColors.outline.withValues(alpha: 0.5),
                      ),
                onPressed: canMarkAll
                    ? () => context
                        .read<NotificationBloc>()
                        .add(const MarkAllNotificationsReadEvent())
                    : null,
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildFilterBar(),
            Expanded(
              child: BlocConsumer<NotificationBloc, NotificationState>(
                listenWhen: (prev, curr) =>
                    prev.actionStatus != curr.actionStatus &&
                    (curr.actionStatus == NotificationActionStatus.success ||
                        curr.actionStatus == NotificationActionStatus.failure),
                listener: (context, state) {
                  if (ModalRoute.of(context)?.isCurrent != true) return;
                  if (state.actionStatus == NotificationActionStatus.success &&
                      (state.actionMessage?.isNotEmpty ?? false)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.actionMessage!),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  } else if (state.actionStatus ==
                      NotificationActionStatus.failure) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          state.actionMessage ??
                              'Failed to update notification.',
                        ),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  if ((state.status == NotificationViewStatus.loading ||
                          state.status == NotificationViewStatus.initial) &&
                      state.notifications.isEmpty) {
                    return const SkeletonListLoader();
                  }

                  if (state.status == NotificationViewStatus.error &&
                      state.notifications.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: _onRefresh,
                      child: LayoutBuilder(
                        builder: (context, constraints) => SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: ErrorViewWidget(
                              message: state.errorMessage ??
                                  'Failed to load notifications.',
                              onRetry: () => context
                                  .read<NotificationBloc>()
                                  .add(const LoadNotificationsEvent()),
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  if (state.notifications.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: _onRefresh,
                      child: LayoutBuilder(
                        builder: (context, constraints) => SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: EmptyStateWidget(
                              icon: Icons.notifications_none_outlined,
                              title: state.unreadOnly
                                  ? 'No Unread Notifications'
                                  : 'No Notifications Yet',
                              description: state.unreadOnly
                                  ? 'You are all caught up! Switch to All to review past alerts.'
                                  : 'Activity alerts for customers, sites, staff, and inspections will appear here.',
                              buttonText: state.unreadOnly
                                  ? 'Show All Notifications'
                                  : 'Refresh',
                              onButtonPressed: () {
                                if (state.unreadOnly) {
                                  context.read<NotificationBloc>().add(
                                        const FilterNotificationsEvent(false),
                                      );
                                } else {
                                  context.read<NotificationBloc>().add(
                                        const LoadNotificationsEvent(),
                                      );
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  final isLoadingMore =
                      state.status == NotificationViewStatus.loadingMore;

                  return RefreshIndicator(
                    onRefresh: _onRefresh,
                    child: ListView.separated(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(AppSizes.pageMargin),
                      itemCount: state.notifications.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        if (index >= state.notifications.length) {
                          return PaginationFooter(
                            isLoadingMore: isLoadingMore,
                            hasMore: state.hasMore,
                            loadedCount: state.notifications.length,
                            totalCount: state.total,
                            currentPage: state.currentPage,
                            lastPage: state.lastPage,
                            onLoadMore: () => context
                                .read<NotificationBloc>()
                                .add(const LoadMoreNotificationsEvent()),
                          );
                        }
                        return _buildNotificationCard(
                          context,
                          state.notifications[index],
                          isSubmitting: state.isSubmitting,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(
        AppSizes.pageMargin,
        10,
        AppSizes.pageMargin,
        12,
      ),
      child: BlocBuilder<NotificationBloc, NotificationState>(
        buildWhen: (prev, curr) =>
            prev.unreadOnly != curr.unreadOnly ||
            prev.unreadCount != curr.unreadCount ||
            prev.total != curr.total,
        builder: (context, state) {
          return Row(
            children: [
              _FilterChipItem(
                label: 'All',
                selected: !state.unreadOnly,
                onTap: () {
                  if (state.unreadOnly) {
                    context
                        .read<NotificationBloc>()
                        .add(const FilterNotificationsEvent(false));
                  }
                },
              ),
              const SizedBox(width: 8),
              _FilterChipItem(
                label: state.unreadCount > 0
                    ? 'Unread (${state.unreadCount})'
                    : 'Unread',
                selected: state.unreadOnly,
                onTap: () {
                  if (!state.unreadOnly) {
                    context
                        .read<NotificationBloc>()
                        .add(const FilterNotificationsEvent(true));
                  }
                },
              ),
              const Spacer(),
              if (state.total > 0)
                Text(
                  '${state.total} total',
                  style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildNotificationCard(
    BuildContext context,
    NotificationItemEntity item, {
    required bool isSubmitting,
  }) {
    final visual = NotificationVisualStyle.fromNotification(item);
    final isUnread = !item.isRead;

    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.adminNotificationDetails,
        arguments: item,
      ),
      borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isUnread
              ? AppColors.primaryContainer.withValues(alpha: 0.16)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
          border: Border.all(
            color: isUnread
                ? AppColors.primary.withValues(alpha: 0.35)
                : AppColors.outlineVariant,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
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
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isUnread)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(top: 6, right: 6),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      Expanded(
                        child: Text(
                          item.title,
                          style: TextStyles.titleMd.copyWith(
                            fontWeight:
                                isUnread ? FontWeight.w700 : FontWeight.w600,
                            color: AppColors.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        item.timeAgo,
                        style: TextStyles.bodySm.copyWith(
                          color: AppColors.outline,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    style: TextStyles.bodySm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusSm),
                          border: Border.all(color: AppColors.outlineVariant),
                        ),
                        child: Text(
                          item.formattedType,
                          style: TextStyles.labelSm.copyWith(
                            color: AppColors.outline,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (isUnread)
                        InkWell(
                          onTap: isSubmitting
                              ? null
                              : () => context
                                  .read<NotificationBloc>()
                                  .add(MarkNotificationReadEvent(item.id)),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.done,
                                  size: 14,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Mark read',
                                  style: TextStyles.labelSm.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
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

class _FilterChipItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: TextStyles.labelMd.copyWith(
            color: selected ? AppColors.onPrimary : AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
