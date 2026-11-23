import '../utils/logger.dart';

class AnalyticsService {
  void logEvent(String eventName, [Map<String, dynamic>? parameters]) {
    AppLogger.info('Analytics Event: $eventName, Params: $parameters');
  }
}
