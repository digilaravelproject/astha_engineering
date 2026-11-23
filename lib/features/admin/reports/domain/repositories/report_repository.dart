import 'package:astha_engineering/core/errors/failures.dart';
import '../../domain/entities/report_entity.dart';

abstract class ReportRepository {
  Future<({List<ReportEntity> reports, Failure? failure})> getReports();
}
