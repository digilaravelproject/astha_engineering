import 'package:astha_engineering/features/admin/customers/data/models/customer_model.dart';

import '../../domain/entities/site_entity.dart';

class SiteModel extends SiteEntity {
  const SiteModel({
    required super.id,
    required super.name,
    required super.customerId,
    required super.customerName,
    super.customer,
    super.stateId,
    required super.state,
    required super.address,
    super.totalEquipment,
    super.email,
    super.phone,
    super.additionalContactDetails,
    super.status,
    super.isActive,
    super.latitude,
    super.longitude,
    super.createdAt,
    super.updatedAt,
  });

  factory SiteModel.fromEntity(SiteEntity entity) {
    return SiteModel(
      id: entity.id,
      name: entity.name,
      customerId: entity.customerId,
      customerName: entity.customerName,
      customer: entity.customer,
      stateId: entity.stateId,
      state: entity.state,
      address: entity.address,
      totalEquipment: entity.totalEquipment,
      email: entity.email,
      phone: entity.phone,
      additionalContactDetails: entity.additionalContactDetails,
      status: entity.status,
      isActive: entity.isActive,
      latitude: entity.latitude,
      longitude: entity.longitude,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  factory SiteModel.fromJson(Map<String, dynamic> json) {
    final rawStatus = json['status']?.toString().trim().toLowerCase();
    final isActiveFlag = json['is_active'] is bool
        ? json['is_active'] as bool
        : (json['is_active']?.toString() == '1' ||
            (rawStatus == null || rawStatus == 'active'));
    final statusStr = rawStatus ?? (isActiveFlag ? 'active' : 'inactive');

    final nestedCustomer = json['customer'] is Map
        ? Map<String, dynamic>.from(json['customer'] as Map)
        : null;
    final nestedState = json['state'] is Map
        ? Map<String, dynamic>.from(json['state'] as Map)
        : null;
    final equipmentsList =
        json['equipments'] is List ? json['equipments'] as List : null;

    final customerIdStr =
        (json['customer_id'] ?? nestedCustomer?['id'] ?? '').toString();
    final customerNameStr =
        (nestedCustomer?['company_name'] ?? json['customer_name'] ?? '')
            .toString();

    final stateIdStr =
        (json['state_id'] ?? nestedState?['id'] ?? '').toString();
    final stateNameStr = (nestedState?['name'] ??
            (json['state'] is String ? json['state'] : '') ??
            '')
        .toString();

    return SiteModel(
      id: (json['id'] ?? '').toString(),
      name: (json['site_name'] ?? json['name'] ?? '').toString(),
      customerId: customerIdStr,
      customerName: customerNameStr,
      customer: nestedCustomer != null
          ? CustomerModel.fromJson(nestedCustomer)
          : null,
      stateId: stateIdStr,
      state: stateNameStr,
      address: (json['full_address'] ?? json['address'] ?? '').toString(),
      totalEquipment: _parseInt(
        json['equipments_count'] ??
            json['total_equipment'] ??
            equipmentsList?.length,
      ),
      email: (json['email'] ?? nestedCustomer?['email'] ?? '').toString(),
      phone: (json['mobile_number'] ??
              json['phone_number'] ??
              json['phone'] ??
              json['contact_phone'] ??
              nestedCustomer?['mobile_number'] ??
              '')
          .toString(),
      additionalContactDetails:
          (json['additional_contact_details'] ?? '').toString(),
      status: statusStr,
      isActive: isActiveFlag,
      latitude: _parseDouble(json['latitude']),
      longitude: _parseDouble(json['longitude']),
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
    );
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString().trim());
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

  /// JSON payload expected by `POST /api/admin/sites` and `PATCH /api/admin/sites/{id}`.
  Map<String, dynamic> toApiJson({bool includeCustomerId = true}) {
    final parsedCustomerId = int.tryParse(customerId.trim());
    final parsedStateId = int.tryParse(stateId.trim());

    return {
      if (includeCustomerId && parsedCustomerId != null)
        'customer_id': parsedCustomerId,
      'state_id': ?parsedStateId,
      'site_name': name.trim(),
      'full_address': address.trim(),
      'latitude': ?latitude,
      'longitude': ?longitude,
      if (email.trim().isNotEmpty) 'email': email.trim(),
      if (phone.trim().isNotEmpty) 'mobile_number': phone.trim(),
      if (additionalContactDetails.trim().isNotEmpty)
        'additional_contact_details': additionalContactDetails.trim(),
      'status': isActive ? 'active' : 'inactive',
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'site_name': name,
      'customer_id': customerId,
      'customer_name': customerName,
      'state_id': stateId,
      'state': state,
      'full_address': address,
      'equipments_count': totalEquipment,
      'email': email,
      'mobile_number': phone,
      'additional_contact_details': additionalContactDetails,
      'is_active': isActive,
      'status': status,
      'latitude': latitude,
      'longitude': longitude,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
