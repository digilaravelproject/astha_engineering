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
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final roleStr = json['role'] as String? ?? 'admin';
    UserRole parsedRole;
    if (roleStr == 'officer') {
      parsedRole = UserRole.inspectionOfficer;
    } else if (roleStr == 'customer') {
      parsedRole = UserRole.customer;
    } else {
      parsedRole = UserRole.admin;
    }

    return UserModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      roleCode: roleStr,
      role: parsedRole,
      phone: json['phone'] as String?,
      companyName: json['company_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      employeeCode: json['employee_code'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': roleCode,
      'phone': phone,
      'company_name': companyName,
      'avatar_url': avatarUrl,
      'employee_code': employeeCode,
    };
  }
}
