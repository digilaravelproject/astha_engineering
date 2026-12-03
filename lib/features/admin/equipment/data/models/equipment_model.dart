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
    super.siteAddress,
    super.customerContactPerson,
    super.customerEmail,
    super.customerPhone,
    super.customerAddress,
    super.certificates,
  });

  factory EquipmentModel.fromJson(Map<String, dynamic> json) {
    final siteMap = json['site'] is Map<String, dynamic>
        ? json['site'] as Map<String, dynamic>
        : null;
    final customerMap = siteMap != null && siteMap['customer'] is Map<String, dynamic>
        ? siteMap['customer'] as Map<String, dynamic>
        : null;

    final rawCondition = (json['condition_status'] ?? json['condition'] ?? 'operational')
        .toString()
        .toLowerCase();
    final isActive = json['is_active'];
    final statusLabel = isActive is bool
        ? (isActive ? 'Active' : 'Inactive')
        : (json['status']?.toString().isNotEmpty == true
            ? (json['status'].toString().toLowerCase() == 'inactive'
                ? 'Inactive'
                : 'Active')
            : 'Active');
    final conditionLabel = _mapConditionLabel(rawCondition);

    final specs = <String, String>{};
    if (json['specifications'] is Map<String, dynamic>) {
      (json['specifications'] as Map<String, dynamic>).forEach((k, v) {
        if (v != null) specs[k] = v.toString();
      });
    }
    if (json['short_name'] != null && json['short_name'].toString().isNotEmpty) {
      specs['Short Name'] = json['short_name'].toString();
    }
    if (json['model'] != null && json['model'].toString().isNotEmpty) {
      specs['Model'] = json['model'].toString();
    }
    if (json['rated_capacity'] != null && json['rated_capacity'].toString().isNotEmpty) {
      specs['Rated Capacity'] = json['rated_capacity'].toString();
    }
    if (json['swl_capacity'] != null && json['swl_capacity'].toString().isNotEmpty) {
      specs['SWL Capacity'] = json['swl_capacity'].toString();
    }
    if (json['description'] != null && json['description'].toString().isNotEmpty) {
      specs['Description'] = json['description'].toString();
    }
    if (json['remarks'] != null && json['remarks'].toString().isNotEmpty) {
      specs['Remarks'] = json['remarks'].toString();
    }

    final modelVal = json['model']?.toString() ?? '';
    final codeVal = json['equipment_code']?.toString() ?? '';

    final certsRaw = json['certificates'] as List<dynamic>? ?? const [];
    final certs = certsRaw
        .whereType<Map<String, dynamic>>()
        .map(
          (c) => EquipmentCertificateEntity(
            id: c['id']?.toString() ?? '',
            certificateNumber: c['certificate_number']?.toString() ?? '',
            title: c['title']?.toString() ?? 'Certificate',
            issuedAt: c['issued_at']?.toString() ?? '',
            expiresAt: c['expires_at']?.toString(),
            fileUrl: c['file_url']?.toString() ?? '',
          ),
        )
        .toList();

    return EquipmentModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      equipmentCode: codeVal.isNotEmpty ? codeVal : modelVal,
      serialNumber: json['serial_number']?.toString() ?? '',
      customerId: (json['customer_id'] ?? siteMap?['customer_id'])?.toString() ?? '',
      customerName: (json['customer_name'] ?? customerMap?['company_name'])?.toString() ?? '',
      siteId: (json['site_id'] ?? siteMap?['id'])?.toString() ?? '',
      siteName: (json['site_name'] ?? siteMap?['site_name'])?.toString() ?? '',
      category: (json['category'] ?? json['short_name'])?.toString() ?? 'General',
      manufacturer: json['manufacturer']?.toString() ?? '',
      installationDate: (json['installed_at'] ?? json['installation_date'])?.toString() ?? '',
      status: statusLabel,
      condition: conditionLabel,
      lastInspectionDate: json['last_inspection_date']?.toString(),
      nextInspectionDate: (json['next_inspection_at'] ?? json['next_inspection_date'])?.toString(),
      specifications: specs,
      siteAddress: siteMap?['full_address']?.toString() ?? '',
      customerContactPerson: customerMap?['contact_person_name']?.toString() ?? '',
      customerEmail: customerMap?['email']?.toString() ?? '',
      customerPhone: customerMap?['mobile_number']?.toString() ?? '',
      customerAddress: customerMap?['billing_address']?.toString() ?? '',
      certificates: certs,
    );
  }

  static String _mapConditionLabel(String raw) {
    if (raw.isEmpty) return '';
    return raw[0].toUpperCase() + raw.substring(1);
  }

  factory EquipmentModel.fromEntity(EquipmentEntity e) {
    return EquipmentModel(
      id: e.id,
      name: e.name,
      equipmentCode: e.equipmentCode,
      serialNumber: e.serialNumber,
      customerId: e.customerId,
      customerName: e.customerName,
      siteId: e.siteId,
      siteName: e.siteName,
      category: e.category,
      manufacturer: e.manufacturer,
      installationDate: e.installationDate,
      status: e.status,
      condition: e.condition,
      lastInspectionDate: e.lastInspectionDate,
      nextInspectionDate: e.nextInspectionDate,
      specifications: e.specifications,
    );
  }

  Map<String, dynamic> toCreateJson() {
    final parsedSiteId = int.tryParse(siteId);
    final modelVal = specifications['Model'] ?? equipmentCode;
    final shortName = specifications['Short Name'] ?? '';
    final ratedCapacity = specifications['Rated Capacity'] ?? '';
    final swlCapacity = specifications['SWL Capacity'] ?? '';
    final description = specifications['Description'] ?? '';
    final remarks = specifications['Remarks'] ?? '';
    return {
      'site_id': parsedSiteId ?? siteId,
      'name': name,
      'model': modelVal,
      'serial_number': serialNumber,
      'manufacturer': manufacturer,
      if (shortName.isNotEmpty) 'short_name': shortName,
      if (equipmentCode.isNotEmpty) 'equipment_code': equipmentCode,
      if (ratedCapacity.isNotEmpty) 'rated_capacity': ratedCapacity,
      if (swlCapacity.isNotEmpty) 'swl_capacity': swlCapacity,
      if (description.isNotEmpty) 'description': description,
      if (remarks.isNotEmpty) 'remarks': remarks,
      'status': status.toLowerCase(),
    };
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
