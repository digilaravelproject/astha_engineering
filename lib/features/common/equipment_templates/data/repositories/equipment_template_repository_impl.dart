import '../../domain/entities/equipment_template_entity.dart';
import '../../domain/repositories/equipment_template_repository.dart';
import '../datasources/equipment_template_local_datasource.dart';
import '../datasources/equipment_template_remote_datasource.dart';

class EquipmentTemplateRepositoryImpl implements EquipmentTemplateRepository {
  final EquipmentTemplateRemoteDataSource remoteDataSource;
  final EquipmentTemplateLocalDataSource localDataSource;

  EquipmentTemplateRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<List<EquipmentTemplateEntity>> getTemplates() async {
    return await remoteDataSource.fetchTemplates();
  }

  @override
  Future<EquipmentTemplateEntity?> getTemplateById(String id) async {
    final templates = await getTemplates();
    if (templates.isEmpty) return null;
    try {
      return templates.firstWhere((t) => t.id == id);
    } catch (_) {
      return templates.first;
    }
  }
}
