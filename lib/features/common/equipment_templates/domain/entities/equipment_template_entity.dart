import 'package:equatable/equatable.dart';

class TemplateFieldEntity extends Equatable {
  final String code;
  final String label;
  final String type; // text, select, date, number
  final String? hint;
  final List<String> options;

  const TemplateFieldEntity({
    required this.code,
    required this.label,
    required this.type,
    this.hint,
    this.options = const [],
  });

  @override
  List<Object?> get props => [code, label, type, hint, options];
}

class CheckpointItemEntity extends Equatable {
  final String code;
  final String title;
  final List<String> options;

  const CheckpointItemEntity({
    required this.code,
    required this.title,
    required this.options,
  });

  @override
  List<Object?> get props => [code, title, options];
}

class TestFieldEntity extends Equatable {
  final String id;
  final String label;
  final String type;
  final List<String> options;

  const TestFieldEntity({
    required this.id,
    required this.label,
    required this.type,
    this.options = const [],
  });

  @override
  List<Object?> get props => [id, label, type, options];
}

class EquipmentTemplateEntity extends Equatable {
  final String id;
  final String name;
  final String subtitle;
  final String documentCode;
  final String icon;
  final List<TemplateFieldEntity> identificationFields;
  final List<CheckpointItemEntity> checkpoints;
  final List<TestFieldEntity> tests;

  const EquipmentTemplateEntity({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.documentCode,
    required this.icon,
    required this.identificationFields,
    required this.checkpoints,
    this.tests = const [],
  });

  @override
  List<Object?> get props => [
        id,
        name,
        subtitle,
        documentCode,
        icon,
        identificationFields,
        checkpoints,
        tests,
      ];
}
