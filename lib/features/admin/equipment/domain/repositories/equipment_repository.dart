import 'package:astha_engineering/core/errors/failures.dart';
import '../../domain/entities/equipment_entity.dart';

abstract class EquipmentRepository {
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
  });

  Future<({EquipmentEntity? equipment, Failure? failure})> getEquipmentById(
    String id,
  );

  Future<({EquipmentEntity? equipment, bool success, Failure? failure})>
      addEquipment(EquipmentEntity equipment);

  Future<({EquipmentEntity? equipment, bool success, Failure? failure})>
      updateEquipment(String id, Map<String, dynamic> body);

  Future<({bool success, Failure? failure})> deleteEquipment(String id);
}
