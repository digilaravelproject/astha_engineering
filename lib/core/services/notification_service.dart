import '../utils/logger.dart';

class NotificationService {
  Future<void> initialize() async {
    AppLogger.info('Notification Service initialized for FCM Data & Local Alerts');
  }

  Future<void> showNotification({required String title, required String body}) async {
    AppLogger.info('Triggering Local Notification: $title - $body');
  }
}
