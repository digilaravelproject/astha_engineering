import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/features/admin/notifications/domain/entities/notification_entity.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';

class AdminNotificationsScreen extends StatelessWidget {
  const AdminNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: CustomAppBar(
        title: 'Notifications & Alerts',
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all, color: AppColors.primary),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Marked all notifications as read')),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<AdminBloc, AdminState>(
          builder: (context, state) {
            final notifications = state is AdminLoadedState ? state.notifications : <NotificationItemEntity>[];

            return ListView.separated(
              padding: const EdgeInsets.all(AppSizes.pageMargin),
              itemCount: notifications.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = notifications[index];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: item.type == 'alert'
                              ? AppColors.errorContainer
                              : (item.type == 'completion' ? AppColors.successContainer : AppColors.secondaryContainer),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          item.type == 'alert'
                              ? Icons.warning_amber
                              : (item.type == 'completion' ? Icons.check_circle : Icons.assignment_turned_in),
                          size: 20,
                          color: item.type == 'alert'
                              ? AppColors.error
                              : (item.type == 'completion' ? AppColors.success : AppColors.secondary),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(item.title, style: TextStyles.titleMd),
                                ),
                                Text(item.timeAgo, style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(item.description, style: TextStyles.bodySm.copyWith(color: AppColors.onSurfaceVariant)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
