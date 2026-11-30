import 'package:astha_engineering/features/admin/dashboard/data/datasources/admin_dashboard_remote_datasource.dart';
import 'package:astha_engineering/features/admin/dashboard/domain/entities/dashboard_counts_entity.dart';
import 'package:astha_engineering/features/admin/dashboard/domain/repositories/admin_dashboard_repository.dart';
import 'package:astha_engineering/features/common/notifications/domain/entities/notification_entity.dart';

class AdminDashboardRepositoryImpl implements AdminDashboardRepository {
  final AdminDashboardRemoteDataSource remoteDataSource;

  AdminDashboardRepositoryImpl({required this.remoteDataSource});

  @override
  Future<
      ({
        DashboardCountsEntity? counts,
        List<NotificationItemEntity> recentFeed,
        String? error,
      })> getDashboardCounts() async {
    try {
      final result = await remoteDataSource.fetchDashboardCounts();
      return (
        counts: result.counts,
        recentFeed: result.recentFeed,
        error: null,
      );
    } catch (e) {
      return (
        counts: null,
        recentFeed: <NotificationItemEntity>[],
        error: e.toString(),
      );
    }
  }
}
