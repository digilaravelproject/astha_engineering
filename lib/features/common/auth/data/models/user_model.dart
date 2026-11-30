import 'package:astha_engineering/shared/models/user_role.dart';
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.roleCode,
    required super.role,
    super.phone,
    super.companyName,
    super.avatarUrl,
    super.employeeCode,
    super.language,
    super.pushNotifications,
    super.biometricLock,
    super.darkMode,
    super.emailVerifiedAt,
    super.createdAt,
    super.updatedAt,
  });

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      name: entity.name,
      email: entity.email,
      roleCode: entity.roleCode,
      role: entity.role,
      phone: entity.phone,
      companyName: entity.companyName,
      avatarUrl: entity.avatarUrl,
      employeeCode: entity.employeeCode,
      language: entity.language,
      pushNotifications: entity.pushNotifications,
      biometricLock: entity.biometricLock,
      darkMode: entity.darkMode,
      emailVerifiedAt: entity.emailVerifiedAt,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json, {String? fallbackRole}) {
    final roleStr = (json['role'] ?? json['account_type'] ?? fallbackRole ?? UserRole.admin.code)
        .toString();
    final parsedRole = UserRole.fromCode(roleStr);

    return UserModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? json['full_name'] ?? json['contact_person_name'] ?? json['company_name'] ?? '')
          .toString(),
      email: (json['email'] ?? '').toString(),
      roleCode: parsedRole.code,
      role: parsedRole,
      phone: (json['phone'] ?? json['mobile_number'] ?? json['phone_number'])?.toString(),
      companyName: (json['enterprise_name'] ?? json['company_name'])?.toString(),
      avatarUrl: (json['avatar_url'] ?? json['profile_image_url'] ?? json['profile_image_path'] ?? json['logo_url'])
          ?.toString(),
      employeeCode: (json['employee_license_code'] ?? json['employee_code'] ?? json['employee_id'])?.toString(),
      language: json['language']?.toString(),
      pushNotifications: _parseBool(json['push_notifications'], defaultValue: true),
      biometricLock: _parseBool(json['biometric_lock'], defaultValue: false),
      darkMode: _parseBool(json['dark_mode'], defaultValue: false),
      emailVerifiedAt: json['email_verified_at']?.toString(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  static bool _parseBool(dynamic value, {required bool defaultValue}) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final lower = value.toLowerCase();
      if (lower == '1' || lower == 'true') return true;
      if (lower == '0' || lower == 'false') return false;
    }
    return defaultValue;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'enterprise_name': companyName,
      'employee_license_code': employeeCode,
      'email': email,
      'phone': phone,
      'profile_image_path': avatarUrl,
      'language': language,
      'push_notifications': pushNotifications,
      'biometric_lock': biometricLock,
      'dark_mode': darkMode,
      'email_verified_at': emailVerifiedAt,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'role': roleCode,
    };
  }
}
