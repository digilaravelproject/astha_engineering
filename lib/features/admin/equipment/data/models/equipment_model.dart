import '../../domain/entities/equipment_entity.dart';

class EquipmentModel extends EquipmentEntity {
  const EquipmentModel({
    required super.id,
    required super.name,
    required super.equipmentCode,
    required super.serialNumber,
    required super.customerId,
    required super.customerName,
    required super.siteId,
    required super.siteName,
    required super.category,
    required super.manufacturer,
    required super.installationDate,
    required super.status,
    required super.condition,
    super.lastInspectionDate,
    super.nextInspectionDate,
    super.specifications,
  });

  factory EquipmentModel.fromJson(Map<String, dynamic> json) {
    return EquipmentModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      equipmentCode: json['equipment_code'] as String? ?? '',
      serialNumber: json['serial_number'] as String? ?? '',
      customerId: json['customer_id'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      siteId: json['site_id'] as String? ?? '',
      siteName: json['site_name'] as String? ?? '',
      category: json['category'] as String? ?? '',
      manufacturer: json['manufacturer'] as String? ?? '',
      installationDate: json['installation_date'] as String? ?? '',
      status: json['status'] as String? ?? 'Operational',
      condition: json['condition'] as String? ?? 'Good',
      lastInspectionDate: json['last_inspection_date'] as String?,
      nextInspectionDate: json['next_inspection_date'] as String?,
      specifications: (json['specifications'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, v.toString()),
          ) ??
          {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'equipment_code': equipmentCode,
      'serial_number': serialNumber,
      'customer_id': customerId,
      'customer_name': customerName,
      'site_id': siteId,
      'site_name': siteName,
      'category': category,
      'manufacturer': manufacturer,
      'installation_date': installationDate,
      'status': status,
      'condition': condition,
      'last_inspection_date': lastInspectionDate,
      'next_inspection_date': nextInspectionDate,
      'specifications': specifications,
    };
  }
}
