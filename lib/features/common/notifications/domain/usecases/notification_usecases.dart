import 'package:astha_engineering/core/errors/failures.dart';

import '../entities/notification_entity.dart';
import '../repositories/notification_repository.dart';

class GetNotificationsUseCase {
  final NotificationRepository repository;
  GetNotificationsUseCase(this.repository);

  Future<PaginatedNotificationsResult> call({
    bool unreadOnly = false,
    int page = 1,
    int perPage = 15,
  }) async {
    return await repository.getNotifications(
      unreadOnly: unreadOnly,
      page: page,
      perPage: perPage,
    );
  }
}

class GetNotificationByIdUseCase {
  final NotificationRepository repository;
  GetNotificationByIdUseCase(this.repository);

  Future<({NotificationItemEntity? notification, Failure? failure})> call(
    String id,
  ) async {
    return await repository.getNotificationById(id);
  }
}

class MarkNotificationReadUseCase {
  final NotificationRepository repository;
  MarkNotificationReadUseCase(this.repository);

  Future<
      ({
        NotificationItemEntity? notification,
        String? message,
        Failure? failure,
      })> call(String id) async {
    return await repository.markAsRead(id);
  }
}

class MarkAllNotificationsReadUseCase {
  final NotificationRepository repository;
  MarkAllNotificationsReadUseCase(this.repository);

  Future<({bool success, String? message, Failure? failure})> call() async {
    return await repository.markAllAsRead();
  }
}
