import 'package:astha_engineering/core/errors/exceptions.dart';
import 'package:astha_engineering/core/errors/failures.dart';

import '../../domain/entities/notification_entity.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_datasource.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationRemoteDataSource remoteDataSource;

  NotificationRepositoryImpl({required this.remoteDataSource});

  @override
  Future<PaginatedNotificationsResult> getNotifications({
    bool unreadOnly = false,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final res = await remoteDataSource.getNotifications(
        unreadOnly: unreadOnly,
        page: page,
        perPage: perPage,
      );
      return (
        notifications: List<NotificationItemEntity>.from(res.notifications),
        currentPage: res.currentPage,
        lastPage: res.lastPage,
        total: res.total,
        unreadCount: res.unreadCount,
        failure: null,
      );
    } on ServerException catch (e) {
      return (
        notifications: <NotificationItemEntity>[],
        currentPage: page,
        lastPage: page,
        total: 0,
        unreadCount: 0,
        failure: ServerFailure(e.message),
      );
    } catch (e) {
      return (
        notifications: <NotificationItemEntity>[],
        currentPage: page,
        lastPage: page,
        total: 0,
        unreadCount: 0,
        failure: ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<({NotificationItemEntity? notification, Failure? failure})>
      getNotificationById(String id) async {
    try {
      final item = await remoteDataSource.getNotificationById(id);
      return (notification: item, failure: null);
    } on ServerException catch (e) {
      return (notification: null, failure: ServerFailure(e.message));
    } catch (e) {
      return (notification: null, failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<
      ({
        NotificationItemEntity? notification,
        String? message,
        Failure? failure,
      })> markAsRead(String id) async {
    try {
      final res = await remoteDataSource.markAsRead(id);
      return (
        notification: res.notification,
        message: res.message,
        failure: null,
      );
    } on ServerException catch (e) {
      return (
        notification: null,
        message: null,
        failure: ServerFailure(e.message),
      );
    } catch (e) {
      return (
        notification: null,
        message: null,
        failure: ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<({bool success, String? message, Failure? failure})>
      markAllAsRead() async {
    try {
      final message = await remoteDataSource.markAllAsRead();
      return (success: true, message: message, failure: null);
    } on ServerException catch (e) {
      return (success: false, message: null, failure: ServerFailure(e.message));
    } catch (e) {
      return (success: false, message: null, failure: ServerFailure(e.toString()));
    }
  }
}
