import 'package:astha_engineering/core/errors/failures.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_datasource.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationRemoteDataSource remoteDataSource;

  NotificationRepositoryImpl({required this.remoteDataSource});

  @override
  Future<({List<NotificationItemEntity> notifications, Failure? failure})> getNotifications() async {
    try {
      final res = await remoteDataSource.getNotifications();
      return (notifications: <NotificationItemEntity>[...res], failure: null);
    } catch (e) {
      return (notifications: <NotificationItemEntity>[], failure: ServerFailure(e.toString()));
    }
  }
}
