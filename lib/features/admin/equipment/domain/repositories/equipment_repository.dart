import 'package:astha_engineering/core/errors/failures.dart';
import '../../domain/entities/equipment_entity.dart';

abstract class EquipmentRepository {
  Future<({List<EquipmentEntity> equipment, Failure? failure})> getEquipment();
  Future<({bool success, Failure? failure})> addEquipment(EquipmentEntity equipment);
}
