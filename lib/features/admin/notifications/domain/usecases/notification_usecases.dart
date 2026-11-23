import 'package:astha_engineering/core/errors/failures.dart';
import '../entities/notification_entity.dart';
import '../repositories/notification_repository.dart';

class GetNotificationsUseCase {
  final NotificationRepository repository;
  GetNotificationsUseCase(this.repository);

  Future<({List<NotificationItemEntity> notifications, Failure? failure})> call() async {
    return await repository.getNotifications();
  }
}
