import 'package:astha_engineering/core/errors/failures.dart';
import '../entities/report_entity.dart';
import '../repositories/report_repository.dart';

class GetReportsUseCase {
  final ReportRepository repository;
  GetReportsUseCase(this.repository);

  Future<({List<ReportEntity> reports, Failure? failure})> call() async {
    return await repository.getReports();
  }
}
