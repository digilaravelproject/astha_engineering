import 'package:equatable/equatable.dart';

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
