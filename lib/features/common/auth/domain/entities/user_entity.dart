import 'package:equatable/equatable.dart';
import 'package:astha_engineering/shared/models/user_role.dart';

class UserEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final String roleCode;
  final UserRole role;
  final String? phone;
  final String? companyName;
  final String? avatarUrl;
  final String? employeeCode;
  final String? language;
  final bool pushNotifications;
  final bool biometricLock;
  final bool darkMode;
  final String? emailVerifiedAt;
  final String? createdAt;
  final String? updatedAt;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.roleCode,
    required this.role,
    this.phone,
    this.companyName,
    this.avatarUrl,
    this.employeeCode,
    this.language,
    this.pushNotifications = true,
    this.biometricLock = false,
    this.darkMode = false,
    this.emailVerifiedAt,
    this.createdAt,
    this.updatedAt,
  });

  UserEntity copyWith({
    String? id,
    String? name,
    String? email,
    String? roleCode,
    UserRole? role,
    String? phone,
    String? companyName,
    String? avatarUrl,
    String? employeeCode,
    String? language,
    bool? pushNotifications,
    bool? biometricLock,
    bool? darkMode,
    String? emailVerifiedAt,
    String? createdAt,
    String? updatedAt,
  }) {
    return UserEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      roleCode: roleCode ?? this.roleCode,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      companyName: companyName ?? this.companyName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      employeeCode: employeeCode ?? this.employeeCode,
      language: language ?? this.language,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      biometricLock: biometricLock ?? this.biometricLock,
      darkMode: darkMode ?? this.darkMode,
      emailVerifiedAt: emailVerifiedAt ?? this.emailVerifiedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        roleCode,
        role,
        phone,
        companyName,
        avatarUrl,
        employeeCode,
        language,
        pushNotifications,
        biometricLock,
        darkMode,
        emailVerifiedAt,
        createdAt,
        updatedAt,
      ];
}
