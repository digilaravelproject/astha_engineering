import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/utils/date_time_utils.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/error_view_widget.dart';
import 'package:astha_engineering/core/widgets/skeleton_loader.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import '../../domain/entities/notification_entity.dart';
import '../bloc/notification_bloc.dart';
import '../widgets/notification_widgets.dart';

class NotificationDetailsScreen extends StatefulWidget {
  final NotificationItemEntity? notification;

  const NotificationDetailsScreen({super.key, this.notification});

  @override
  State<NotificationDetailsScreen> createState() =>
      _NotificationDetailsScreenState();
}

class _NotificationDetailsScreenState extends State<NotificationDetailsScreen> {
  bool _hasAutoMarkedRead = false;

  @override
  void initState() {
    super.initState();
    final id = widget.notification?.id;
    if (id != null && id.isNotEmpty) {
      context.read<NotificationBloc>().add(LoadNotificationDetailsEvent(id));
      if (widget.notification != null && !widget.notification!.isRead) {
        _hasAutoMarkedRead = true;
        context.read<NotificationBloc>().add(MarkNotificationReadEvent(id));
      }
    }
  }

  NotificationItemEntity? _resolveNotification(NotificationState state) {
    final targetId = widget.notification?.id;
    if (targetId == null || targetId.isEmpty) {
      return state.selectedNotification ?? widget.notification;
    }
    if (state.selectedNotification?.id == targetId) {
      return state.selectedNotification;
    }
    for (final item in state.notifications) {
      if (item.id == targetId) return item;
    }
    return widget.notification;
  }

  Future<void> _onRefresh() async {
    final id = widget.notification?.id;
    if (id == null || id.isEmpty) return;
    final completer = Completer<void>();
    context.read<NotificationBloc>().add(
          LoadNotificationDetailsEvent(id, completer: completer),
        );
    await completer.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () {},
    );
  }

  String _formatDateTime(DateTime? dt) {
    if (dt == null) return 'Not specified';
    final local = dt.toLocal();
    return '${DateTimeUtils.formatFullDate(local)} at ${DateTimeUtils.formatTime(local)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: const CustomAppBar(title: 'Notification Details'),
      body: BlocConsumer<NotificationBloc, NotificationState>(
        listenWhen: (prev, curr) =>
            prev.selectedNotification != curr.selectedNotification ||
            prev.notifications != curr.notifications,
        listener: (context, state) {
          final n = _resolveNotification(state);
          if (n != null && !n.isRead && !_hasAutoMarkedRead && n.id.isNotEmpty) {
            _hasAutoMarkedRead = true;
            context.read<NotificationBloc>().add(MarkNotificationReadEvent(n.id));
          }
        },
        builder: (context, state) {
          final n = _resolveNotification(state);
          if (n == null && state.isDetailLoading) {
            return const SkeletonDetailLoader();
          }

          if (n == null) {
            return RefreshIndicator(
              onRefresh: _onRefresh,
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: ErrorViewWidget(
                      message: state.detailError ??
                          'Notification details unavailable.',
                      onRetry: widget.notification?.id != null
                          ? () => context.read<NotificationBloc>().add(
                                LoadNotificationDetailsEvent(
                                  widget.notification!.id,
                                ),
                              )
                          : null,
                    ),
                  ),
                ),
              ),
            );
          }

          final visual = NotificationVisualStyle.fromNotification(n);
          final entityRef = formatNotificationEntityRef(n);
          final extraData = n.data;

          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSizes.pageMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (state.isDetailLoading)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: LinearProgressIndicator(minHeight: 2),
                    ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius:
                          BorderRadius.circular(AppSizes.radiusDefault),
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: visual.containerColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            visual.icon,
                            size: 24,
                            color: visual.iconColor,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      n.title,
                                      style: TextStyles.titleLg,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  StatusBadge(
                                    label: n.isRead ? 'Read' : 'Unread',
                                    type: n.isRead
                                        ? BadgeType.neutral
                                        : BadgeType.info,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${n.formattedType} • ${n.timeAgo}',
                                style: TextStyles.bodySm.copyWith(
                                  color: AppColors.outline,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius:
                          BorderRadius.circular(AppSizes.radiusDefault),
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Message', style: TextStyles.titleMd),
                        const SizedBox(height: 10),
                        Text(
                          n.description.isNotEmpty
                              ? n.description
                              : 'No additional message provided.',
                          style: TextStyles.bodyMd.copyWith(
                            color: AppColors.onSurface,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius:
                          BorderRadius.circular(AppSizes.radiusDefault),
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Notification Metadata', style: TextStyles.titleMd),
                        const SizedBox(height: 12),
                        _buildDetailRow(
                          'Notification ID',
                          n.id.isNotEmpty ? '#${n.id}' : 'Not specified',
                          isMono: n.id.isNotEmpty,
                        ),
                        _buildDetailRow('Event Type', n.formattedType),
                        if ((n.entityType ?? '').isNotEmpty)
                          _buildDetailRow(
                            'Entity Type',
                            capitalizeWord(n.entityType),
                          ),
                        if ((n.entityId ?? '').isNotEmpty)
                          _buildDetailRow(
                            'Reference ID',
                            entityRef,
                            isMono: true,
                          ),
                        _buildDetailRow('Status', n.isRead ? 'Read' : 'Unread'),
                        _buildDetailRow(
                          'Received At',
                          _formatDateTime(n.createdAt),
                        ),
                        if (n.readAt != null)
                          _buildDetailRow('Read At', _formatDateTime(n.readAt)),
                      ],
                    ),
                  ),
                  if (extraData != null && extraData.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusDefault),
                        border: Border.all(color: AppColors.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Additional Info', style: TextStyles.titleMd),
                          const SizedBox(height: 12),
                          for (final entry in extraData.entries)
                            _buildDetailRow(
                              capitalizeWord(
                                entry.key.replaceAll('_', ' '),
                              ),
                              entry.value?.toString() ?? 'Not specified',
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isMono = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyles.bodySm.copyWith(color: AppColors.outline),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: isMono
                  ? TextStyles.monoSm
                  : TextStyles.bodyMd.copyWith(color: AppColors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
