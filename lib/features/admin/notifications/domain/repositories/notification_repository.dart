import 'package:astha_engineering/core/errors/failures.dart';
import '../../domain/entities/notification_entity.dart';

abstract class NotificationRepository {
  Future<({List<NotificationItemEntity> notifications, Failure? failure})> getNotifications();
}
