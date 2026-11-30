import '../entities/officer_dashboard_entity.dart';

abstract class OfficerDashboardRepository {
  Future<({OfficerDashboardDataEntity? data, String? error})> getOfficerDashboard();
}
