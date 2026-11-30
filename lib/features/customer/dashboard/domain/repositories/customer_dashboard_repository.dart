import '../entities/customer_dashboard_entity.dart';

abstract class CustomerDashboardRepository {
  Future<({CustomerDashboardDataEntity? data, String? error})>
      getCustomerDashboard();
}
