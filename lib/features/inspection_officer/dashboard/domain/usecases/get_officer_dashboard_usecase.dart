import '../entities/officer_dashboard_entity.dart';
import '../repositories/officer_dashboard_repository.dart';

class GetOfficerDashboardUseCase {
  final OfficerDashboardRepository repository;

  GetOfficerDashboardUseCase(this.repository);

  Future<({OfficerDashboardDataEntity? data, String? error})> call() {
    return repository.getOfficerDashboard();
  }
}
