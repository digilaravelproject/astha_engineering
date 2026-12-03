import '../../domain/entities/equipment_template_entity.dart';

class TemplateFieldModel extends TemplateFieldEntity {
  const TemplateFieldModel({
    required super.code,
    required super.label,
    required super.type,
    super.inputType,
    super.hint,
    super.unit,
    super.options = const [],
    super.isRequired = false,
  });

  factory TemplateFieldModel.fromJson(Map<String, dynamic> json) {
    return TemplateFieldModel(
      code: json['code'] as String? ?? json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      type: json['type'] as String? ?? 'text',
      inputType: json['inputType'] as String? ??
          json['keyboardType'] as String? ??
          json['type'] as String?,
      hint: json['hint'] as String?,
      unit: json['unit'] as String?,
      options: (json['options'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      isRequired: json['isRequired'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'label': label,
        'type': type,
        if (inputType != null) 'inputType': inputType,
        if (hint != null) 'hint': hint,
        if (unit != null) 'unit': unit,
        if (options.isNotEmpty) 'options': options,
        'isRequired': isRequired,
      };
}

class CheckpointItemModel extends CheckpointItemEntity {
  const CheckpointItemModel({
    required super.code,
    required super.title,
    super.type = 'radio',
    super.inputType,
    required super.options,
    super.isRequired = false,
    super.unit,
    super.inputHint,
  });

  factory CheckpointItemModel.fromJson(Map<String, dynamic> json) {
    return CheckpointItemModel(
      code: json['code'] as String? ?? '',
      title: json['title'] as String? ?? '',
      type: json['type'] as String? ?? 'radio',
      inputType: json['inputType'] as String?,
      options: (json['options'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['Ok', 'Not Ok'],
      isRequired: json['isRequired'] as bool? ?? false,
      unit: json['unit'] as String?,
      inputHint: json['inputHint'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'title': title,
        'type': type,
        if (inputType != null) 'inputType': inputType,
        'options': options,
        'isRequired': isRequired,
        if (unit != null) 'unit': unit,
        if (inputHint != null) 'inputHint': inputHint,
      };
}

class TestOptionModel extends TestOptionEntity {
  const TestOptionModel({
    required super.id,
    required super.label,
    super.fields = const [],
  });

  factory TestOptionModel.fromJson(Map<String, dynamic> json) {
    return TestOptionModel(
      id: json['id']?.toString() ?? '',
      label: json['label'] as String? ?? '',
      fields: (json['fields'] as List<dynamic>?)
              ?.map((f) => TemplateFieldModel.fromJson(f as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'fields': fields.map((f) => (f as TemplateFieldModel).toJson()).toList(),
      };
}

class TestFieldModel extends TestFieldEntity {
  const TestFieldModel({
    required super.code,
    required super.title,
    super.type = 'radio',
    super.inputType,
    super.isRequired = false,
    super.options = const [],
  });

  factory TestFieldModel.fromJson(Map<String, dynamic> json) {
    return TestFieldModel(
      code: json['code'] as String? ?? json['id'] as String? ?? '',
      title: json['title'] as String? ?? json['label'] as String? ?? '',
      type: json['type'] as String? ?? 'radio',
      inputType: json['inputType'] as String?,
      isRequired: json['isRequired'] as bool? ?? false,
      options: (json['options'] as List<dynamic>?)?.map((opt) {
        if (opt is Map<String, dynamic>) {
          return TestOptionModel.fromJson(opt);
        }
        return TestOptionModel(id: opt.toString(), label: opt.toString());
      }).toList() ?? const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'title': title,
        'type': type,
        if (inputType != null) 'inputType': inputType,
        'isRequired': isRequired,
        'options': options.map((o) => (o as TestOptionModel).toJson()).toList(),
      };
}

class ResultOptionModel extends ResultOptionEntity {
  const ResultOptionModel({
    required super.id,
    required super.label,
  });

  factory ResultOptionModel.fromJson(Map<String, dynamic> json) {
    return ResultOptionModel(
      id: json['id']?.toString() ?? '',
      label: json['label'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
      };
}

class ResultSectionModel extends ResultSectionEntity {
  const ResultSectionModel({
    super.code = 'result',
    super.title = 'Overall Inspection Result',
    super.type = 'radio',
    super.isRequired = false,
    super.options = const [],
  });

  factory ResultSectionModel.fromJson(Map<String, dynamic> json) {
    return ResultSectionModel(
      code: json['code'] as String? ?? 'result',
      title: json['title'] as String? ?? 'Overall Inspection Result',
      type: json['type'] as String? ?? 'radio',
      isRequired: json['isRequired'] as bool? ?? false,
      options: (json['options'] as List<dynamic>?)
              ?.map((o) => ResultOptionModel.fromJson(o as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'title': title,
        'type': type,
        'isRequired': isRequired,
        'options': options.map((o) => (o as ResultOptionModel).toJson()).toList(),
      };
}

class TemplateSignatureModel extends TemplateSignatureEntity {
  const TemplateSignatureModel({
    required super.id,
    required super.title,
    required super.signerRole,
    super.signerNameHint,
    super.signerDesignationHint,
    super.signerPhoneHint,
    super.signerName,
    super.signerDesignation,
    super.signerPhone,
    required super.signatureLabel,
    super.isRequired = false,
    super.isVisible = true,
  });

  factory TemplateSignatureModel.fromJson(Map<String, dynamic> json) {
    return TemplateSignatureModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      signerRole: json['signerRole'] as String? ?? json['role'] as String? ?? '',
      signerNameHint: json['signerNameHint'] as String? ?? json['signerName'] as String?,
      signerDesignationHint: json['signerDesignationHint'] as String? ?? json['signerDesignation'] as String?,
      signerPhoneHint: json['signerPhoneHint'] as String? ?? json['signerPhone'] as String?,
      signerName: json['signerName'] as String?,
      signerDesignation: json['signerDesignation'] as String?,
      signerPhone: json['signerPhone'] as String?,
      signatureLabel: json['signatureLabel'] as String? ?? 'Digital Signature',
      isRequired: json['isRequired'] as bool? ?? false,
      isVisible: json['isVisible'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'signerRole': signerRole,
        if (signerNameHint != null) 'signerNameHint': signerNameHint,
        if (signerDesignationHint != null) 'signerDesignationHint': signerDesignationHint,
        if (signerPhoneHint != null) 'signerPhoneHint': signerPhoneHint,
        'signatureLabel': signatureLabel,
        'isRequired': isRequired,
        'isVisible': isVisible,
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
    super.additionalInfo = const [],
    super.signatures = EquipmentTemplateEntity.defaultSignatures,
    super.result,
  });

  factory EquipmentTemplateModel.fromJson(Map<String, dynamic> json) {
    // Additional info parsing (handles list, single map, or legacy string)
    List<TemplateFieldModel> additionalInfoList = [];
    if (json['additionalInfo'] is List) {
      additionalInfoList = (json['additionalInfo'] as List)
          .map((f) => TemplateFieldModel.fromJson(f as Map<String, dynamic>))
          .toList();
    } else if (json['additionalInfo'] is Map<String, dynamic>) {
      additionalInfoList = [
        TemplateFieldModel.fromJson(json['additionalInfo'] as Map<String, dynamic>)
      ];
    } else if (json['additionalInfoLabel'] != null &&
        (json['additionalInfoLabel'] as String).isNotEmpty) {
      additionalInfoList = [
        TemplateFieldModel(
          code: '3.37',
          label: json['additionalInfoLabel'] as String,
          type: 'text',
          inputType: 'text',
          hint: 'Enter any additional site observations or notes...',
        )
      ];
    }

    // Result parsing
    ResultSectionModel? resultSection;
    if (json['result'] is Map<String, dynamic>) {
      resultSection = ResultSectionModel.fromJson(json['result'] as Map<String, dynamic>);
    } else if (json['resultOptions'] is List) {
      resultSection = ResultSectionModel(
        options: (json['resultOptions'] as List)
            .map((r) => ResultOptionModel.fromJson(r as Map<String, dynamic>))
            .toList(),
      );
    }

    return EquipmentTemplateModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      documentCode: json['documentCode'] as String? ?? '',
      icon: json['icon'] as String? ?? 'engineering',
      identificationFields: (json['identificationFields'] as List<dynamic>?)
              ?.map((f) => TemplateFieldModel.fromJson(f as Map<String, dynamic>))
              .toList() ??
          const [],
      checkpoints: (json['checkpoints'] as List<dynamic>?)
              ?.map((c) => CheckpointItemModel.fromJson(c as Map<String, dynamic>))
              .toList() ??
          const [],
      tests: (json['tests'] as List<dynamic>?)
              ?.map((t) => TestFieldModel.fromJson(t as Map<String, dynamic>))
              .toList() ??
          const [],
      additionalInfo: additionalInfoList,
      signatures: (json['signatures'] as List<dynamic>?)
              ?.map((s) => TemplateSignatureModel.fromJson(s as Map<String, dynamic>))
              .toList() ??
          EquipmentTemplateEntity.defaultSignatures,
      result: resultSection,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'subtitle': subtitle,
        'documentCode': documentCode,
        'icon': icon,
        'identificationFields': identificationFields
            .map((f) => (f as TemplateFieldModel).toJson())
            .toList(),
        'checkpoints': checkpoints
            .map((c) => (c as CheckpointItemModel).toJson())
            .toList(),
        'tests': tests.map((t) => (t as TestFieldModel).toJson()).toList(),
        'additionalInfo': additionalInfo
            .map((f) => (f as TemplateFieldModel).toJson())
            .toList(),
        if (result != null)
          'result': (result as ResultSectionModel).toJson(),
        'signatures': signatures
            .map((s) => s is TemplateSignatureModel
                ? s.toJson()
                : {
                    'id': s.id,
                    'title': s.title,
                    'signerRole': s.signerRole,
                    if (s.signerNameHint != null) 'signerNameHint': s.signerNameHint,
                    if (s.signerDesignationHint != null)
                      'signerDesignationHint': s.signerDesignationHint,
                    if (s.signerPhoneHint != null) 'signerPhoneHint': s.signerPhoneHint,
                    'signatureLabel': s.signatureLabel,
                    'isRequired': s.isRequired,
                    'isVisible': s.isVisible,
                  })
            .toList(),
      };
}
