import 'package:astha_engineering/core/errors/failures.dart';
import '../../domain/entities/report_entity.dart';
import '../../domain/repositories/report_repository.dart';
import '../datasources/report_remote_datasource.dart';

class ReportRepositoryImpl implements ReportRepository {
  final ReportRemoteDataSource remoteDataSource;

  ReportRepositoryImpl({required this.remoteDataSource});

  @override
  Future<({List<ReportEntity> reports, Failure? failure})> getReports() async {
    try {
      final res = await remoteDataSource.getReports();
      return (reports: <ReportEntity>[...res], failure: null);
    } catch (e) {
      return (reports: <ReportEntity>[], failure: ServerFailure(e.toString()));
    }
  }
}
