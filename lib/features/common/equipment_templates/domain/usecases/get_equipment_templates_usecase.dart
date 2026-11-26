import '../entities/equipment_template_entity.dart';
import '../repositories/equipment_template_repository.dart';

class GetEquipmentTemplatesUseCase {
  final EquipmentTemplateRepository repository;

  GetEquipmentTemplatesUseCase(this.repository);

  Future<List<EquipmentTemplateEntity>> call() async {
    return await repository.getTemplates();
  }

  Future<EquipmentTemplateEntity?> getById(String id) async {
    return await repository.getTemplateById(id);
  }
}
