import '../entities/equipment_template_entity.dart';

abstract class EquipmentTemplateRepository {
  Future<List<EquipmentTemplateEntity>> getTemplates();
  Future<EquipmentTemplateEntity?> getTemplateById(String id);
}
