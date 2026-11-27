import 'package:astha_engineering/core/errors/failures.dart';

import '../../domain/entities/notification_entity.dart';

typedef PaginatedNotificationsResult = ({
  List<NotificationItemEntity> notifications,
  int currentPage,
  int lastPage,
  int total,
  int unreadCount,
  Failure? failure,
});

abstract class NotificationRepository {
  Future<PaginatedNotificationsResult> getNotifications({
    bool unreadOnly = false,
    int page = 1,
    int perPage = 15,
  });

  Future<({NotificationItemEntity? notification, Failure? failure})>
      getNotificationById(String id);

  Future<
      ({
        NotificationItemEntity? notification,
        String? message,
        Failure? failure,
      })> markAsRead(String id);

  Future<({bool success, String? message, Failure? failure})> markAllAsRead();
}
