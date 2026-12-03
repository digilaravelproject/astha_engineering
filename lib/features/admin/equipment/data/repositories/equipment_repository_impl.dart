import 'package:astha_engineering/core/errors/exceptions.dart';
import 'package:astha_engineering/core/errors/failures.dart';
import '../../domain/entities/equipment_entity.dart';
import '../../domain/repositories/equipment_repository.dart';
import '../datasources/equipment_remote_datasource.dart';
import '../models/equipment_model.dart';

class EquipmentRepositoryImpl implements EquipmentRepository {
  final EquipmentRemoteDataSource remoteDataSource;

  EquipmentRepositoryImpl({required this.remoteDataSource});

  @override
  Future<
      ({
        List<EquipmentEntity> equipment,
        int currentPage,
        int lastPage,
        int total,
        Failure? failure,
      })> getEquipment({
    int page = 1,
    int perPage = 15,
    String? conditionStatus,
    String? siteId,
  }) async {
    try {
      final res = await remoteDataSource.getEquipment(
        page: page,
        perPage: perPage,
        conditionStatus: conditionStatus,
        siteId: siteId,
      );
      return (
        equipment: res.items.cast<EquipmentEntity>(),
        currentPage: res.currentPage,
        lastPage: res.lastPage,
        total: res.total,
        failure: null,
      );
    } on ServerException catch (e) {
      return (
        equipment: const <EquipmentEntity>[],
        currentPage: 1,
        lastPage: 1,
        total: 0,
        failure: ServerFailure(e.message),
      );
    } catch (e) {
      return (
        equipment: const <EquipmentEntity>[],
        currentPage: 1,
        lastPage: 1,
        total: 0,
        failure: ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<({EquipmentEntity? equipment, Failure? failure})> getEquipmentById(
    String id,
  ) async {
    try {
      final item = await remoteDataSource.getEquipmentById(id);
      return (equipment: item, failure: null);
    } on ServerException catch (e) {
      return (equipment: null, failure: ServerFailure(e.message));
    } catch (e) {
      return (equipment: null, failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<({EquipmentEntity? equipment, bool success, Failure? failure})>
      addEquipment(EquipmentEntity equipment) async {
    try {
      final created = await remoteDataSource.addEquipment(
        EquipmentModel.fromEntity(equipment),
      );
      return (equipment: created, success: true, failure: null);
    } on ServerException catch (e) {
      return (equipment: null, success: false, failure: ServerFailure(e.message));
    } catch (e) {
      return (
        equipment: null,
        success: false,
        failure: ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<({EquipmentEntity? equipment, bool success, Failure? failure})>
      updateEquipment(String id, Map<String, dynamic> body) async {
    try {
      final updated = await remoteDataSource.updateEquipment(id, body);
      return (equipment: updated, success: true, failure: null);
    } on ServerException catch (e) {
      return (equipment: null, success: false, failure: ServerFailure(e.message));
    } catch (e) {
      return (
        equipment: null,
        success: false,
        failure: ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<({bool success, Failure? failure})> deleteEquipment(String id) async {
    try {
      final ok = await remoteDataSource.deleteEquipment(id);
      return (success: ok, failure: null);
    } on ServerException catch (e) {
      return (success: false, failure: ServerFailure(e.message));
    } catch (e) {
      return (success: false, failure: ServerFailure(e.toString()));
    }
  }
}
