import 'package:astha_engineering/features/admin/dashboard/domain/entities/dashboard_counts_entity.dart';
import 'package:astha_engineering/features/common/notifications/domain/entities/notification_entity.dart';

abstract class AdminDashboardRepository {
  Future<
      ({
        DashboardCountsEntity? counts,
        List<NotificationItemEntity> recentFeed,
        String? error,
      })> getDashboardCounts();
}
