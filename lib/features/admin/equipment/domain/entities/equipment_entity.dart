import 'package:equatable/equatable.dart';

class EquipmentCertificateEntity extends Equatable {
  final String id;
  final String certificateNumber;
  final String title;
  final String issuedAt;
  final String? expiresAt;
  final String fileUrl;

  const EquipmentCertificateEntity({
    required this.id,
    required this.certificateNumber,
    required this.title,
    required this.issuedAt,
    this.expiresAt,
    required this.fileUrl,
  });

  @override
  List<Object?> get props =>
      [id, certificateNumber, title, issuedAt, expiresAt, fileUrl];
}

class EquipmentEntity extends Equatable {
  final String id;
  final String name;
  final String equipmentCode;
  final String serialNumber;
  final String customerId;
  final String customerName;
  final String siteId;
  final String siteName;
  final String category;
  final String manufacturer;
  final String installationDate;
  final String status; // Operational, Critical, Maintenance
  final String condition; // Good, Moderate, Critical
  final String? lastInspectionDate;
  final String? nextInspectionDate;
  final Map<String, String> specifications;
  final String siteAddress;
  final String customerContactPerson;
  final String customerEmail;
  final String customerPhone;
  final String customerAddress;
  final List<EquipmentCertificateEntity> certificates;

  const EquipmentEntity({
    required this.id,
    required this.name,
    required this.equipmentCode,
    required this.serialNumber,
    required this.customerId,
    required this.customerName,
    required this.siteId,
    required this.siteName,
    required this.category,
    required this.manufacturer,
    required this.installationDate,
    required this.status,
    required this.condition,
    this.lastInspectionDate,
    this.nextInspectionDate,
    this.specifications = const {},
    this.siteAddress = '',
    this.customerContactPerson = '',
    this.customerEmail = '',
    this.customerPhone = '',
    this.customerAddress = '',
    this.certificates = const [],
  });

  @override
  List<Object?> get props => [
        id,
        name,
        equipmentCode,
        serialNumber,
        customerId,
        customerName,
        siteId,
        siteName,
        category,
        manufacturer,
        installationDate,
        status,
        condition,
        lastInspectionDate,
        nextInspectionDate,
        specifications,
      ];
}
