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
  });

  @override
  List<Object?> get props => [id, name, email, roleCode, role, phone, companyName, avatarUrl, employeeCode];
}
