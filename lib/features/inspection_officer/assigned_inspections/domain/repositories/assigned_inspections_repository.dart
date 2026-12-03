import 'package:astha_engineering/core/errors/failures.dart';
import 'package:astha_engineering/features/admin/inspections/domain/entities/inspection_entity.dart';

abstract class AssignedInspectionsRepository {
  Future<
      ({
        List<InspectionEntity> inspections,
        int currentPage,
        int lastPage,
        int total,
        Failure? failure,
      })> getAssignedInspections({
    int page = 1,
    int perPage = 15,
    String? status,
    bool today = false,
  });

  Future<({InspectionEntity? inspection, Failure? failure})>
      getAssignedSiteDetails(String id);

  Future<({bool success, Failure? failure})> completeInspection(
    String id,
    Map<String, dynamic> payload,
  );

  Future<
      ({
        List<InspectionEntity> inspections,
        int currentPage,
        int lastPage,
        int total,
        Failure? failure,
      })> getHistory({
    int page = 1,
    int perPage = 15,
    String? equipmentId,
  });
}
