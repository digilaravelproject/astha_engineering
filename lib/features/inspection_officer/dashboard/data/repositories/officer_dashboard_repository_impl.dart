import '../datasources/officer_dashboard_remote_datasource.dart';
import '../../domain/entities/officer_dashboard_entity.dart';
import '../../domain/repositories/officer_dashboard_repository.dart';

class OfficerDashboardRepositoryImpl implements OfficerDashboardRepository {
  final OfficerDashboardRemoteDataSource remoteDataSource;

  OfficerDashboardRepositoryImpl({required this.remoteDataSource});

  @override
  Future<({OfficerDashboardDataEntity? data, String? error})>
      getOfficerDashboard() async {
    try {
      final result = await remoteDataSource.fetchOfficerDashboard();
      return (data: result, error: null);
    } catch (e) {
      return (data: null, error: e.toString());
    }
  }
}
