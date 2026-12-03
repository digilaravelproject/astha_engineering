import 'package:astha_engineering/core/errors/exceptions.dart';
import 'package:astha_engineering/core/errors/failures.dart';
import 'package:astha_engineering/features/admin/inspections/domain/entities/inspection_entity.dart';
import '../../domain/repositories/assigned_inspections_repository.dart';
import '../datasources/assigned_inspections_remote_datasource.dart';

class AssignedInspectionsRepositoryImpl
    implements AssignedInspectionsRepository {
  final AssignedInspectionsRemoteDataSource remoteDataSource;

  AssignedInspectionsRepositoryImpl({required this.remoteDataSource});

  @override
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
  }) async {
    try {
      final res = await remoteDataSource.getAssignedInspections(
        page: page,
        perPage: perPage,
        status: status,
        today: today,
      );
      return (
        inspections: res.items,
        currentPage: res.currentPage,
        lastPage: res.lastPage,
        total: res.total,
        failure: null,
      );
    } on ServerException catch (e) {
      return (
        inspections: const <InspectionEntity>[],
        currentPage: 1,
        lastPage: 1,
        total: 0,
        failure: ServerFailure(e.message),
      );
    } catch (e) {
      return (
        inspections: const <InspectionEntity>[],
        currentPage: 1,
        lastPage: 1,
        total: 0,
        failure: ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<({InspectionEntity? inspection, Failure? failure})>
      getAssignedSiteDetails(String id) async {
    try {
      final item = await remoteDataSource.getAssignedSiteDetails(id);
      return (inspection: item, failure: null);
    } on ServerException catch (e) {
      return (inspection: null, failure: ServerFailure(e.message));
    } catch (e) {
      return (inspection: null, failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<({bool success, Failure? failure})> completeInspection(
    String id,
    Map<String, dynamic> payload,
  ) async {
    try {
      final ok = await remoteDataSource.completeInspection(id, payload);
      return (success: ok, failure: null);
    } on ServerException catch (e) {
      return (success: false, failure: ServerFailure(e.message));
    } catch (e) {
      return (success: false, failure: ServerFailure(e.toString()));
    }
  }

  @override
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
  }) async {
    try {
      final res = await remoteDataSource.getHistory(
        page: page,
        perPage: perPage,
        equipmentId: equipmentId,
      );
      return (
        inspections: res.items,
        currentPage: res.currentPage,
        lastPage: res.lastPage,
        total: res.total,
        failure: null,
      );
    } on ServerException catch (e) {
      return (
        inspections: const <InspectionEntity>[],
        currentPage: 1,
        lastPage: 1,
        total: 0,
        failure: ServerFailure(e.message),
      );
    } catch (e) {
      return (
        inspections: const <InspectionEntity>[],
        currentPage: 1,
        lastPage: 1,
        total: 0,
        failure: ServerFailure(e.toString()),
      );
    }
  }
}
