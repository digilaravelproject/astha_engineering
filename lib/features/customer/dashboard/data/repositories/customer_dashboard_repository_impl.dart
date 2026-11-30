import '../datasources/customer_dashboard_remote_datasource.dart';
import '../../domain/entities/customer_dashboard_entity.dart';
import '../../domain/repositories/customer_dashboard_repository.dart';

class CustomerDashboardRepositoryImpl implements CustomerDashboardRepository {
  final CustomerDashboardRemoteDataSource remoteDataSource;

  CustomerDashboardRepositoryImpl({required this.remoteDataSource});

  @override
  Future<({CustomerDashboardDataEntity? data, String? error})>
      getCustomerDashboard() async {
    try {
      final result = await remoteDataSource.fetchCustomerDashboard();
      return (data: result, error: null);
    } catch (e) {
      return (data: null, error: e.toString());
    }
  }
}
