import 'package:astha_engineering/core/errors/failures.dart';
import '../entities/inspection_entity.dart';
import '../repositories/inspection_repository.dart';

class GetInspectionsUseCase {
  final InspectionRepository repository;
  GetInspectionsUseCase(this.repository);

  Future<({List<InspectionEntity> inspections, Failure? failure})> call() async {
    return await repository.getInspections();
  }
}

class AssignInspectionUseCase {
  final InspectionRepository repository;
  AssignInspectionUseCase(this.repository);

  Future<({bool success, Failure? failure})> call(InspectionEntity inspection) async {
    return await repository.assignInspection(inspection);
  }
}

class RescheduleInspectionUseCase {
  final InspectionRepository repository;
  RescheduleInspectionUseCase(this.repository);

  Future<({bool success, Failure? failure})> call(String inspectionId, String newDate) async {
    return await repository.rescheduleInspection(inspectionId, newDate);
  }
}
