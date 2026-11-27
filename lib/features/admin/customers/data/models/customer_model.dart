import '../../domain/entities/customer_entity.dart';

class CustomerModel extends CustomerEntity {
  const CustomerModel({
    required super.id,
    super.adminId,
    required super.name,
    required super.contactPerson,
    required super.email,
    required super.phone,
    super.gstNumber,
    required super.address,
    super.pincode,
    super.logoPath,
    super.logoUrl,
    super.totalSites,
    super.totalEquipment,
    super.status,
    super.isActive,
    super.createdAt,
    super.updatedAt,
  });

  factory CustomerModel.fromEntity(CustomerEntity entity) {
    return CustomerModel(
      id: entity.id,
      adminId: entity.adminId,
      name: entity.name,
      contactPerson: entity.contactPerson,
      email: entity.email,
      phone: entity.phone,
      gstNumber: entity.gstNumber,
      address: entity.address,
      pincode: entity.pincode,
      logoPath: entity.logoPath,
      logoUrl: entity.logoUrl,
      totalSites: entity.totalSites,
      totalEquipment: entity.totalEquipment,
      status: entity.status,
      isActive: entity.isActive,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    final rawStatus = json['status']?.toString().trim().toLowerCase();
    final isActiveFlag = json['is_active'] is bool
        ? json['is_active'] as bool
        : (json['is_active']?.toString() == '1' ||
            (rawStatus == null || rawStatus == 'active'));
    final statusStr = rawStatus ?? (isActiveFlag ? 'active' : 'inactive');

    final sitesList = json['sites'] is List ? json['sites'] as List : null;
    final sitesCount = _parseInt(
      json['sites_count'] ?? json['total_sites'] ?? sitesList?.length,
    );

    return CustomerModel(
      id: (json['id'] ?? '').toString(),
      adminId: _readNullableString(json['admin_id']),
      name: (json['company_name'] ?? json['name'] ?? '').toString(),
      contactPerson: (json['contact_person_name'] ?? json['contact_person'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['mobile_number'] ?? json['phone'] ?? '').toString(),
      gstNumber: (json['gst_number'] ?? '').toString(),
      address: (json['billing_address'] ?? json['address'] ?? '').toString(),
      pincode: (json['pincode'] ?? '').toString(),
      logoPath: _readNullableString(json['logo_path']),
      logoUrl: _readNullableString(json['logo_url'] ?? json['avatar_url']),
      totalSites: sitesCount,
      totalEquipment: _parseInt(
        json['equipment_count'] ?? json['total_equipment'],
      ),
      status: statusStr,
      isActive: isActiveFlag,
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
    );
  }

  static String? _readNullableString(dynamic value) {
    if (value == null) return null;
    final trimmed = value.toString().trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  /// Multipart fields expected by `POST /api/admin/customers`.
  Map<String, String> toFormFields() {
    return {
      'company_name': name.trim(),
      'contact_person_name': contactPerson.trim(),
      'email': email.trim(),
      'mobile_number': phone.trim(),
      if (gstNumber.trim().isNotEmpty) 'gst_number': gstNumber.trim().toUpperCase(),
      'billing_address': address.trim(),
      if (pincode.trim().isNotEmpty) 'pincode': pincode.trim(),
      'status': isActive ? 'active' : 'inactive',
    };
  }

  /// JSON payload expected by `PATCH /api/admin/customers/{id}`.
  Map<String, dynamic> toApiJson() {
    return {
      'company_name': name.trim(),
      'contact_person_name': contactPerson.trim(),
      'email': email.trim(),
      'mobile_number': phone.trim(),
      if (gstNumber.trim().isNotEmpty) 'gst_number': gstNumber.trim().toUpperCase(),
      'billing_address': address.trim(),
      if (pincode.trim().isNotEmpty) 'pincode': pincode.trim(),
      'status': isActive ? 'active' : 'inactive',
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'admin_id': adminId,
      'company_name': name,
      'contact_person_name': contactPerson,
      'email': email,
      'mobile_number': phone,
      'gst_number': gstNumber,
      'billing_address': address,
      'pincode': pincode,
      'logo_path': logoPath,
      'logo_url': logoUrl,
      'sites_count': totalSites,
      'total_equipment': totalEquipment,
      'is_active': isActive,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
