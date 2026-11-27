import 'package:equatable/equatable.dart';
import 'package:astha_engineering/shared/models/user_role.dart';

class OfficerEntity extends Equatable {
  final String id;
  final String? adminId;
  final String name;
  final String officerCode;
  final String email;
  final String phone;
  final String certification;
  final UserRole role;
  final String? profileImagePath;
  final String? avatarUrl;
  final int activeInspectionsCount;
  final int completedCount;
  final String status;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const OfficerEntity({
    required this.id,
    this.adminId,
    required this.name,
    required this.officerCode,
    required this.email,
    required this.phone,
    this.certification = '',
    this.role = UserRole.inspectionOfficer,
    this.profileImagePath,
    this.avatarUrl,
    this.activeInspectionsCount = 0,
    this.completedCount = 0,
    this.status = 'active',
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  String get statusLabel => isActive ? 'Active' : 'Inactive';
  String get apiStatus => isActive ? 'active' : 'inactive';

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'OF';
    if (parts.length == 1) {
      return parts.first.length >= 2
          ? parts.first.substring(0, 2).toUpperCase()
          : parts.first.toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  OfficerEntity copyWith({
    String? id,
    String? adminId,
    String? name,
    String? officerCode,
    String? email,
    String? phone,
    String? certification,
    UserRole? role,
    String? profileImagePath,
    String? avatarUrl,
    int? activeInspectionsCount,
    int? completedCount,
    String? status,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    final resolvedActive = isActive ?? this.isActive;
    return OfficerEntity(
      id: id ?? this.id,
      adminId: adminId ?? this.adminId,
      name: name ?? this.name,
      officerCode: officerCode ?? this.officerCode,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      certification: certification ?? this.certification,
      role: role ?? this.role,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      activeInspectionsCount: activeInspectionsCount ?? this.activeInspectionsCount,
      completedCount: completedCount ?? this.completedCount,
      status: status ?? (resolvedActive ? 'active' : 'inactive'),
      isActive: resolvedActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        adminId,
        name,
        officerCode,
        email,
        phone,
        certification,
        role,
        profileImagePath,
        avatarUrl,
        activeInspectionsCount,
        completedCount,
        status,
        isActive,
        createdAt,
        updatedAt,
      ];
}
