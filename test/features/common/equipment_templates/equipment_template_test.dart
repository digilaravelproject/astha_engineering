import 'dart:convert';
import 'dart:io';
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
        {"code": "1.1", "label": "Name of Manufacturer", "type": "text", "inputType": "text", "isRequired": false},
        {"code": "1.4", "label": "Crane type", "type": "select", "options": ["Self erecting", "Luffing", "Stationery"], "isRequired": false}
      ],
      "checkpoints": [
        {"code": "3.1", "title": "Earthing", "type": "radio", "options": ["Ok", "Not Ok"], "isRequired": false},
        {"code": "3.12", "title": "Lightning Arrestor", "type": "radio", "options": ["Yes", "No"], "isRequired": false}
      ],
      "tests": [
        {
          "code": "test_selection",
          "title": "Test",
          "type": "radio",
          "isRequired": false,
          "options": [
            {"id": "visual", "label": "Visual Test", "fields": []}
          ]
        }
      ],
      "additionalInfo": [
        {
          "code": "3.37",
          "label": "Any Other Important information not covered in check list:",
          "type": "text",
          "inputType": "text",
          "isRequired": false
        }
      ],
      "signatures": [
        {
          "id": "customer",
          "title": "Customer / Site Witness Endorsement",
          "signerRole": "Customer Representative",
          "signerNameHint": "Enter witness name",
          "signerDesignationHint": "Site In-Charge",
          "signerPhoneHint": "Enter mobile",
          "signatureLabel": "Customer Digital Signature",
          "isRequired": false,
          "isVisible": true
        },
        {
          "id": "inspector",
          "title": "Inspection Officer / Auditor Certification",
          "signerRole": "Inspection Officer",
          "signerNameHint": "Enter inspector name",
          "signerDesignationHint": "Senior Safety Auditor",
          "signatureLabel": "Inspector Digital Signature",
          "isRequired": false,
          "isVisible": true
        }
      ],
      "result": {
        "code": "result",
        "title": "Overall Inspection Result",
        "type": "radio",
        "isRequired": false,
        "options": [
          {"id": "FIT_FOR_USE", "label": "Fit for use"},
          {"id": "NEED_REPAIRS", "label": "Need repairs"},
          {"id": "UNFIT_FOR_USE", "label": "Unfit for use"}
        ]
      }
    }
    ''';

    test('should properly parse EquipmentTemplateModel from JSON', () {
      final Map<String, dynamic> map = jsonDecode(sampleJson) as Map<String, dynamic>;
      final model = EquipmentTemplateModel.fromJson(map);

      expect(model.id, equals('TOWER_CRANE_LUFFING_CRANE'));
      expect(model.name, equals('Tower Crane / Luffing Crane'));
      expect(model.documentCode, equals('ASLE-CHK-TC-01'));
      expect(model.identificationFields.length, equals(2));
      expect(model.identificationFields[0].inputType, equals('text'));
      expect(model.identificationFields[0].isRequired, isFalse);
      expect(model.identificationFields[1].options, contains('Self erecting'));
      expect(model.identificationFields[1].isRequired, isFalse);
      expect(model.checkpoints.length, equals(2));
      expect(model.checkpoints[0].isRequired, isFalse);
      expect(model.checkpoints[0].options, equals(['Ok', 'Not Ok']));
      expect(model.checkpoints[1].isRequired, isFalse);
      expect(model.checkpoints[1].options, equals(['Yes', 'No']));
      expect(model.additionalInfo.length, equals(1));
      expect(model.additionalInfo[0].code, equals('3.37'));
      expect(model.resultOptions.length, equals(3));
      expect(model.resultOptions[0].label, equals('Fit for use'));
      expect(model.resultOptions[1].label, equals('Need repairs'));
      expect(model.resultOptions[2].label, equals('Unfit for use'));
      expect(model.signatures.length, equals(2));
      expect(model.signatures[0].id, equals('customer'));
      expect(model.signatures[0].signerNameHint, equals('Enter witness name'));
      expect(model.signatures[0].isRequired, isFalse);
      expect(model.signatures[0].isVisible, isTrue);
      expect(model.signatures[1].id, equals('inspector'));
      expect(model.signatures[1].signerNameHint, equals('Enter inspector name'));
      expect(model.signatures[1].isRequired, isFalse);
      expect(model.signatures[1].isVisible, isTrue);
    });

    test('should successfully load and parse all assets/data/equipment_checklist_templates.json templates', () {
      final file = File('assets/data/equipment_checklist_templates.json');
      expect(file.existsSync(), isTrue);

      final content = file.readAsStringSync();
      final data = jsonDecode(content) as Map<String, dynamic>;
      final list = (data['templates'] as List<dynamic>)
          .map((e) => EquipmentTemplateModel.fromJson(e as Map<String, dynamic>))
          .toList();

      expect(list.length, equals(3));

      // 1. Tower Crane
      final tc = list[0];
      expect(tc.id, equals('TOWER_CRANE_LUFFING_CRANE'));
      expect(tc.checkpoints.length, equals(29));
      expect(tc.tests.length, equals(1));
      expect(tc.tests[0].options.length, equals(2));
      expect(tc.additionalInfo, isEmpty);
      expect(tc.resultOptions.length, equals(3));

      // 2. Passenger / Material Hoist
      final mh = list[1];
      expect(mh.id, equals('PASSENGER_MATERIAL_HOIST'));
      expect(mh.checkpoints.length, equals(36));
      expect(mh.checkpoints[34].code, equals('3.35'));
      expect(mh.checkpoints[34].inputType, equals('drop_test'));
      expect(mh.checkpoints[35].code, equals('3.36'));
      expect(mh.checkpoints[35].inputType, equals('text'));
      expect(mh.additionalInfo.length, equals(1));
      expect(mh.additionalInfo[0].code, equals('3.37'));
      expect(mh.resultOptions.length, equals(3));

      // 3. SRP / Cradles
      final rsp = list[2];
      expect(rsp.id, equals('ROPE_SUSPENDED_PLATFORM_CRADLES'));
      expect(rsp.checkpoints.length, equals(29));
      expect(rsp.checkpoints[28].code, equals('3.29'));
      expect(rsp.checkpoints[28].inputType, equals('number'));
      expect(rsp.checkpoints[28].unit, equals('kg'));
      expect(rsp.additionalInfo.length, equals(1));
      expect(rsp.additionalInfo[0].code, equals('3.30'));
      expect(rsp.resultOptions.length, equals(3));
    });
  });
}
