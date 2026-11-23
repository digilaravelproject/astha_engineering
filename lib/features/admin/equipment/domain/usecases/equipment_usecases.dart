import 'package:astha_engineering/core/errors/failures.dart';
import '../entities/equipment_entity.dart';
import '../repositories/equipment_repository.dart';

class GetEquipmentUseCase {
  final EquipmentRepository repository;
  GetEquipmentUseCase(this.repository);

  Future<({List<EquipmentEntity> equipment, Failure? failure})> call() async {
    return await repository.getEquipment();
  }
}

class AddEquipmentUseCase {
  final EquipmentRepository repository;
  AddEquipmentUseCase(this.repository);

  Future<({bool success, Failure? failure})> call(EquipmentEntity equipment) async {
    return await repository.addEquipment(equipment);
  }
}
