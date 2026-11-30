import '../entities/customer_dashboard_entity.dart';
import '../repositories/customer_dashboard_repository.dart';

class GetCustomerDashboardUseCase {
  final CustomerDashboardRepository repository;

  GetCustomerDashboardUseCase(this.repository);

  Future<({CustomerDashboardDataEntity? data, String? error})> call() {
    return repository.getCustomerDashboard();
  }
}
