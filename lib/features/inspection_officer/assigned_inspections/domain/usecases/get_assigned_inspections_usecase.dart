import 'package:astha_engineering/core/errors/failures.dart';
import 'package:astha_engineering/features/admin/inspections/domain/entities/inspection_entity.dart';
import '../repositories/assigned_inspections_repository.dart';

class GetAssignedInspectionsUseCase {
  final AssignedInspectionsRepository repository;
  GetAssignedInspectionsUseCase(this.repository);

  Future<
      ({
        List<InspectionEntity> inspections,
        int currentPage,
        int lastPage,
        int total,
        Failure? failure,
      })> call({
    int page = 1,
    int perPage = 15,
    String? status,
    bool today = false,
  }) =>
      repository.getAssignedInspections(
        page: page,
        perPage: perPage,
        status: status,
        today: today,
      );
}

class GetAssignedSiteDetailsUseCase {
  final AssignedInspectionsRepository repository;
  GetAssignedSiteDetailsUseCase(this.repository);

  Future<({InspectionEntity? inspection, Failure? failure})> call(String id) =>
      repository.getAssignedSiteDetails(id);
}

class CompleteInspectionUseCase {
  final AssignedInspectionsRepository repository;
  CompleteInspectionUseCase(this.repository);

  Future<({bool success, Failure? failure})> call(
    String id,
    Map<String, dynamic> payload,
  ) =>
      repository.completeInspection(id, payload);
}

class GetOfficerHistoryUseCase {
  final AssignedInspectionsRepository repository;
  GetOfficerHistoryUseCase(this.repository);

  Future<
      ({
        List<InspectionEntity> inspections,
        int currentPage,
        int lastPage,
        int total,
        Failure? failure,
      })> call({
    int page = 1,
    int perPage = 15,
    String? equipmentId,
  }) =>
      repository.getHistory(
        page: page,
        perPage: perPage,
        equipmentId: equipmentId,
      );
}
