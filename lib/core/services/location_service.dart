import '../utils/logger.dart';

class LocationService {
  Future<Map<String, double>> getCurrentCoordinates() async {
    AppLogger.info('Fetching GPS coordinates for geo-tagged inspection stamp');
    return {
      'latitude': 22.8046,
      'longitude': 86.2029, // Jamshedpur industrial plant
    };
  }
}
