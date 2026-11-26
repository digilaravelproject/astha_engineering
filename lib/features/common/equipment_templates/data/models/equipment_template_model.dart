import '../../domain/entities/equipment_template_entity.dart';

class TemplateFieldModel extends TemplateFieldEntity {
  const TemplateFieldModel({
    required super.code,
    required super.label,
    required super.type,
    super.hint,
    super.options = const [],
  });

  factory TemplateFieldModel.fromJson(Map<String, dynamic> json) {
    return TemplateFieldModel(
      code: json['code'] as String? ?? '',
      label: json['label'] as String? ?? '',
      type: json['type'] as String? ?? 'text',
      hint: json['hint'] as String?,
      options: (json['options'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'label': label,
        'type': type,
        'hint': hint,
        'options': options,
      };
}

class CheckpointItemModel extends CheckpointItemEntity {
  const CheckpointItemModel({
    required super.code,
    required super.title,
    required super.options,
  });

  factory CheckpointItemModel.fromJson(Map<String, dynamic> json) {
    return CheckpointItemModel(
      code: json['code'] as String? ?? '',
      title: json['title'] as String? ?? '',
      options: (json['options'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const ['Ok', 'Not Ok'],
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'title': title,
        'options': options,
      };
}

class TestFieldModel extends TestFieldEntity {
  const TestFieldModel({
    required super.id,
    required super.label,
    required super.type,
    super.options = const [],
  });

  factory TestFieldModel.fromJson(Map<String, dynamic> json) {
    return TestFieldModel(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      type: json['type'] as String? ?? 'text',
      options: (json['options'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'type': type,
        'options': options,
      };
}

class EquipmentTemplateModel extends EquipmentTemplateEntity {
  const EquipmentTemplateModel({
    required super.id,
    required super.name,
    required super.subtitle,
    required super.documentCode,
    required super.icon,
    required super.identificationFields,
    required super.checkpoints,
    super.tests = const [],
  });

  factory EquipmentTemplateModel.fromJson(Map<String, dynamic> json) {
    return EquipmentTemplateModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      documentCode: json['documentCode'] as String? ?? '',
      icon: json['icon'] as String? ?? 'engineering',
      identificationFields: (json['identificationFields'] as List<dynamic>?)
              ?.map((e) => TemplateFieldModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      checkpoints: (json['checkpoints'] as List<dynamic>?)
              ?.map((e) => CheckpointItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      tests: (json['tests'] as List<dynamic>?)
              ?.map((e) => TestFieldModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'subtitle': subtitle,
        'documentCode': documentCode,
        'icon': icon,
        'identificationFields': identificationFields.map((f) => (f as TemplateFieldModel).toJson()).toList(),
        'checkpoints': checkpoints.map((c) => (c as CheckpointItemModel).toJson()).toList(),
        'tests': tests.map((t) => (t as TestFieldModel).toJson()).toList(),
      };
}
