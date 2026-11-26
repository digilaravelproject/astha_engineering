import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:astha_engineering/features/common/equipment_templates/data/models/equipment_template_model.dart';

void main() {
  group('EquipmentTemplateModel Tests', () {
    const sampleJson = '''
    {
      "id": "TOWER_CRANE_LUFFING_CRANE",
      "name": "Tower Crane / Luffing Crane",
      "subtitle": "Inspection Checklist for Tower Crane / Luffing Crane",
      "documentCode": "ASLE-CHK-TC-01",
      "icon": "precision_manufacturing",
      "identificationFields": [
        {"code": "1.1", "label": "Name of Manufacturer", "type": "text"},
        {"code": "1.4", "label": "Crane type", "type": "select", "options": ["Self erecting", "Luffing", "Stationery"]}
      ],
      "checkpoints": [
        {"code": "3.1", "title": "Earthing", "options": ["Ok", "Not Ok"]},
        {"code": "3.12", "title": "Lightning Arrestor", "options": ["Yes", "No"]}
      ],
      "tests": [
        {"id": "visual", "label": "Visual Test", "type": "boolean"}
      ]
    }
    ''';

    test('should properly parse EquipmentTemplateModel from JSON', () {
      final Map<String, dynamic> map = jsonDecode(sampleJson) as Map<String, dynamic>;
      final model = EquipmentTemplateModel.fromJson(map);

      expect(model.id, equals('TOWER_CRANE_LUFFING_CRANE'));
      expect(model.name, equals('Tower Crane / Luffing Crane'));
      expect(model.documentCode, equals('ASLE-CHK-TC-01'));
      expect(model.identificationFields.length, equals(2));
      expect(model.identificationFields[1].options, contains('Self erecting'));
      expect(model.checkpoints.length, equals(2));
      expect(model.checkpoints[0].options, equals(['Ok', 'Not Ok']));
      expect(model.checkpoints[1].options, equals(['Yes', 'No']));
    });
  });
}
