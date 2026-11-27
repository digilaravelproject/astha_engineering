import 'package:astha_engineering/shared/models/user_role.dart';

import '../../domain/entities/officer_entity.dart';

class OfficerModel extends OfficerEntity {
  const OfficerModel({
    required super.id,
    super.adminId,
    required super.name,
    required super.officerCode,
    required super.email,
    required super.phone,
    super.certification,
    super.role,
    super.profileImagePath,
    super.avatarUrl,
    super.activeInspectionsCount,
    super.completedCount,
    super.status,
    super.isActive,
    super.createdAt,
    super.updatedAt,
  });

  factory OfficerModel.fromEntity(OfficerEntity entity) {
    return OfficerModel(
      id: entity.id,
      adminId: entity.adminId,
      name: entity.name,
      officerCode: entity.officerCode,
      email: entity.email,
      phone: entity.phone,
      certification: entity.certification,
      role: entity.role,
      profileImagePath: entity.profileImagePath,
      avatarUrl: entity.avatarUrl,
      activeInspectionsCount: entity.activeInspectionsCount,
      completedCount: entity.completedCount,
      status: entity.status,
      isActive: entity.isActive,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  factory OfficerModel.fromJson(Map<String, dynamic> json) {
    final rawStatus = json['status']?.toString().trim().toLowerCase();
    final isActiveFlag = json['is_active'] is bool
        ? json['is_active'] as bool
        : (json['is_active']?.toString() == '1' ||
            (rawStatus == null || rawStatus == 'active'));

    final statusStr = rawStatus ?? (isActiveFlag ? 'active' : 'inactive');
    final imagePath = _readNullableString(json['profile_image_path']);

    return OfficerModel(
      id: (json['id'] ?? '').toString(),
      adminId: _readNullableString(json['admin_id']),
      name: (json['full_name'] ?? json['name'] ?? '').toString(),
      officerCode: (json['employee_id'] ?? json['officer_code'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['mobile_number'] ?? json['phone'] ?? '').toString(),
      certification: (json['certification'] ?? '').toString(),
      role: UserRole.fromCode(json['role']?.toString()),
      profileImagePath: imagePath,
      avatarUrl: _readAvatarUrl(json),
      activeInspectionsCount: _parseInt(
        json['active_assignments_count'] ?? json['active_inspections_count'],
      ),
      completedCount: _parseInt(
        json['completed_audits_count'] ?? json['completed_count'],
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

  static String? _readAvatarUrl(Map<String, dynamic> json) {
    final url = json['profile_image_url'] ?? json['avatar_url'];
    if (url == null) return null;
    final trimmed = url.toString().trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  /// Multipart fields expected by `POST /api/admin/staff`.
  Map<String, String> toFormFields() {
    return {
      'full_name': name.trim(),
      'employee_id': officerCode.trim(),
      'email': email.trim(),
      'mobile_number': phone.trim(),
      if (certification.trim().isNotEmpty) 'certification': certification.trim(),
      'role': role.staffRoleCode,
      'status': isActive ? 'active' : 'inactive',
    };
  }

  /// JSON payload expected by `PATCH /api/admin/staff/{id}`.
  Map<String, dynamic> toApiJson() {
    return {
      'full_name': name.trim(),
      'employee_id': officerCode.trim(),
      'email': email.trim(),
      'mobile_number': phone.trim(),
      if (certification.trim().isNotEmpty) 'certification': certification.trim(),
      'role': role.staffRoleCode,
      'status': isActive ? 'active' : 'inactive',
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'admin_id': adminId,
      'full_name': name,
      'employee_id': officerCode,
      'email': email,
      'mobile_number': phone,
      'certification': certification,
      'role': role.staffRoleCode,
      'profile_image_path': profileImagePath,
      'profile_image_url': avatarUrl,
      'active_assignments_count': activeInspectionsCount,
      'completed_audits_count': completedCount,
      'is_active': isActive,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
