import 'package:equatable/equatable.dart';

class TemplateFieldEntity extends Equatable {
  final String code;
  final String label;
  final String type; // text, select, date, number, phone
  final String? inputType; // text, number, date, select, etc.
  final String? hint;
  final String? unit;
  final List<String> options;
  final bool isRequired;

  String? get keyboardType => inputType;

  const TemplateFieldEntity({
    required this.code,
    required this.label,
    required this.type,
    this.inputType,
    this.hint,
    this.unit,
    this.options = const [],
    this.isRequired = false,
  });

  @override
  List<Object?> get props => [
    code,
    label,
    type,
    inputType,
    hint,
    unit,
    options,
    isRequired,
  ];
}

class CheckpointItemEntity extends Equatable {
  final String code;
  final String title;
  final String type; // 'radio', 'drop_test', 'text', 'number'
  final String? inputType; // 'drop_test', 'text', 'number'
  final List<String> options;
  final bool isRequired;
  final String? unit;
  final String? inputHint;

  const CheckpointItemEntity({
    required this.code,
    required this.title,
    this.type = 'radio',
    this.inputType,
    required this.options,
    this.isRequired = false,
    this.unit,
    this.inputHint,
  });

  @override
  List<Object?> get props => [
    code,
    title,
    type,
    inputType,
    options,
    isRequired,
    unit,
    inputHint,
  ];
}

class TestOptionEntity extends Equatable {
  final String id;
  final String label;
  final List<TemplateFieldEntity> fields;

  const TestOptionEntity({
    required this.id,
    required this.label,
    this.fields = const [],
  });

  @override
  List<Object?> get props => [id, label, fields];
}

class TestFieldEntity extends Equatable {
  final String code;
  final String title;
  final String type;
  final String? inputType;
  final bool isRequired;
  final List<TestOptionEntity> options;

  // Backwards compatibility getters
  String get id => code;
  String get label => title;
  String? get unit => null;

  const TestFieldEntity({
    required this.code,
    required this.title,
    this.type = 'radio',
    this.inputType,
    this.isRequired = false,
    this.options = const [],
  });

  @override
  List<Object?> get props => [
    code,
    title,
    type,
    inputType,
    isRequired,
    options,
  ];
}

class ResultOptionEntity extends Equatable {
  final String id;
  final String label;

  const ResultOptionEntity({required this.id, required this.label});

  @override
  List<Object?> get props => [id, label];
}

class ResultSectionEntity extends Equatable {
  final String code;
  final String title;
  final String type;
  final bool isRequired;
  final List<ResultOptionEntity> options;

  const ResultSectionEntity({
    this.code = 'result',
    this.title = 'Overall Inspection Result',
    this.type = 'radio',
    this.isRequired = false,
    this.options = const [],
  });

  @override
  List<Object?> get props => [code, title, type, isRequired, options];
}

class TemplateSignatureEntity extends Equatable {
  final String id;
  final String title;
  final String signerRole;
  final String? signerNameHint;
  final String? signerDesignationHint;
  final String? signerPhoneHint;
  final String? signerName;
  final String? signerDesignation;
  final String? signerPhone;
  final String signatureLabel;
  final bool isRequired;
  final bool isVisible;

  const TemplateSignatureEntity({
    required this.id,
    required this.title,
    required this.signerRole,
    this.signerNameHint,
    this.signerDesignationHint,
    this.signerPhoneHint,
    this.signerName,
    this.signerDesignation,
    this.signerPhone,
    required this.signatureLabel,
    this.isRequired = false,
    this.isVisible = true,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        signerRole,
        signerNameHint,
        signerDesignationHint,
        signerPhoneHint,
        signerName,
        signerDesignation,
        signerPhone,
        signatureLabel,
        isRequired,
        isVisible,
      ];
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
  final List<TemplateFieldEntity> additionalInfo;
  final List<TemplateSignatureEntity> signatures;
  final ResultSectionEntity? result;

  TemplateFieldEntity? get additionalInfoField =>
      additionalInfo.isNotEmpty ? additionalInfo.first : null;
  String? get additionalInfoLabel => additionalInfoField?.label;
  List<ResultOptionEntity> get resultOptions =>
      result?.options ?? defaultResults;
  String get testSelectionMode =>
      tests.isNotEmpty ? tests.first.type : 'single';

  static const List<ResultOptionEntity> defaultResults = [
    ResultOptionEntity(id: 'FIT_FOR_USE', label: 'Fit for use'),
    ResultOptionEntity(id: 'NEED_REPAIRS', label: 'Need repairs'),
    ResultOptionEntity(id: 'UNFIT_FOR_USE', label: 'Unfit for use'),
  ];

  static const List<TemplateSignatureEntity> defaultSignatures = [
    TemplateSignatureEntity(
      id: 'CUSTOMER',
      title: '1. Customer / Site Witness Endorsement',
      signerRole: 'Customer Representative',
      signerNameHint: 'Enter witness / client full name',
      signerDesignationHint: 'Enter official designation & department',
      signerPhoneHint: 'Enter 10-digit mobile number',
      signatureLabel: 'Customer Digital Signature',
      isRequired: false,
      isVisible: true,
    ),
    TemplateSignatureEntity(
      id: 'INSPECTOR',
      title: '2. Inspection Officer / Auditor Certification',
      signerRole: 'Inspection Officer (Lead Auditor)',
      signerNameHint: 'Enter certified inspector full name',
      signerDesignationHint: 'Enter auditor ID & credentials',
      signerPhoneHint: 'GPS Locked • ISO 9001 Compliance',
      signatureLabel: 'Inspector / Auditor Digital Signature',
      isRequired: false,
      isVisible: true,
    ),
  ];

  const EquipmentTemplateEntity({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.documentCode,
    required this.icon,
    required this.identificationFields,
    required this.checkpoints,
    this.tests = const [],
    this.additionalInfo = const [],
    this.signatures = defaultSignatures,
    this.result,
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
    additionalInfo,
    signatures,
    result,
  ];
}
