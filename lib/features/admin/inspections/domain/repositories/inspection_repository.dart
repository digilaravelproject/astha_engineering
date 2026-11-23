import 'package:astha_engineering/core/errors/failures.dart';
import '../../domain/entities/inspection_entity.dart';

abstract class InspectionRepository {
  Future<({List<InspectionEntity> inspections, Failure? failure})> getInspections();
  Future<({bool success, Failure? failure})> assignInspection(InspectionEntity inspection);
  Future<({bool success, Failure? failure})> rescheduleInspection(String inspectionId, String newDate);
}
