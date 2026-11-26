import '../../domain/entities/equipment_template_entity.dart';
import '../../domain/repositories/equipment_template_repository.dart';
import '../datasources/equipment_template_local_datasource.dart';

class EquipmentTemplateRepositoryImpl implements EquipmentTemplateRepository {
  final EquipmentTemplateLocalDataSource localDataSource;

  EquipmentTemplateRepositoryImpl({required this.localDataSource});

  @override
  Future<List<EquipmentTemplateEntity>> getTemplates() async {
    return await localDataSource.loadTemplates();
  }

  @override
  Future<EquipmentTemplateEntity?> getTemplateById(String id) async {
    return await localDataSource.loadTemplateById(id);
  }
}
