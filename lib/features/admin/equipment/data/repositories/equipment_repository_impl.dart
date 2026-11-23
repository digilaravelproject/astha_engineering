import 'package:astha_engineering/core/errors/failures.dart';
import '../../domain/entities/equipment_entity.dart';
import '../../domain/repositories/equipment_repository.dart';
import '../datasources/equipment_remote_datasource.dart';
import '../models/equipment_model.dart';

class EquipmentRepositoryImpl implements EquipmentRepository {
  final EquipmentRemoteDataSource remoteDataSource;

  EquipmentRepositoryImpl({required this.remoteDataSource});

  @override
  Future<({List<EquipmentEntity> equipment, Failure? failure})> getEquipment() async {
    try {
      final res = await remoteDataSource.getEquipment();
      return (equipment: <EquipmentEntity>[...res], failure: null);
    } catch (e) {
      return (equipment: <EquipmentEntity>[], failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<({bool success, Failure? failure})> addEquipment(EquipmentEntity equipment) async {
    try {
      final model = EquipmentModel(
        id: equipment.id,
        name: equipment.name,
        equipmentCode: equipment.equipmentCode,
        serialNumber: equipment.serialNumber,
        customerId: equipment.customerId,
        customerName: equipment.customerName,
        siteId: equipment.siteId,
        siteName: equipment.siteName,
        category: equipment.category,
        manufacturer: equipment.manufacturer,
        installationDate: equipment.installationDate,
        status: equipment.status,
        condition: equipment.condition,
        lastInspectionDate: equipment.lastInspectionDate,
        nextInspectionDate: equipment.nextInspectionDate,
        specifications: equipment.specifications,
      );
      final res = await remoteDataSource.addEquipment(model);
      return (success: res, failure: null);
    } catch (e) {
      return (success: false, failure: ServerFailure(e.toString()));
    }
  }
}
