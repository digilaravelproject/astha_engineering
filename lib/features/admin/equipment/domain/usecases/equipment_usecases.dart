import 'package:astha_engineering/core/errors/failures.dart';
import '../entities/equipment_entity.dart';
import '../repositories/equipment_repository.dart';

class GetEquipmentUseCase {
  final EquipmentRepository repository;
  GetEquipmentUseCase(this.repository);

  Future<
      ({
        List<EquipmentEntity> equipment,
        int currentPage,
        int lastPage,
        int total,
        Failure? failure,
      })> call({
    int page = 1,
    int perPage = 15,
    String? conditionStatus,
    String? siteId,
  }) =>
      repository.getEquipment(
        page: page,
        perPage: perPage,
        conditionStatus: conditionStatus,
        siteId: siteId,
      );
}

class GetEquipmentByIdUseCase {
  final EquipmentRepository repository;
  GetEquipmentByIdUseCase(this.repository);

  Future<({EquipmentEntity? equipment, Failure? failure})> call(String id) =>
      repository.getEquipmentById(id);
}

class AddEquipmentUseCase {
  final EquipmentRepository repository;
  AddEquipmentUseCase(this.repository);

  Future<({EquipmentEntity? equipment, bool success, Failure? failure})> call(
    EquipmentEntity equipment,
  ) =>
      repository.addEquipment(equipment);
}

class UpdateEquipmentUseCase {
  final EquipmentRepository repository;
  UpdateEquipmentUseCase(this.repository);

  Future<({EquipmentEntity? equipment, bool success, Failure? failure})> call(
    String id,
    Map<String, dynamic> body,
  ) =>
      repository.updateEquipment(id, body);
}

class DeleteEquipmentUseCase {
  final EquipmentRepository repository;
  DeleteEquipmentUseCase(this.repository);

  Future<({bool success, Failure? failure})> call(String id) =>
      repository.deleteEquipment(id);
}
