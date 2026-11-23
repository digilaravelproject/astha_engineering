import '../../domain/entities/officer_entity.dart';

class OfficerModel extends OfficerEntity {
  const OfficerModel({
    required super.id,
    required super.name,
    required super.officerCode,
    required super.email,
    required super.phone,
    super.avatarUrl,
    required super.activeInspectionsCount,
    required super.completedCount,
    super.status,
  });

  factory OfficerModel.fromJson(Map<String, dynamic> json) {
    return OfficerModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      officerCode: json['officer_code'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
      activeInspectionsCount: json['active_inspections_count'] as int? ?? 0,
      completedCount: json['completed_count'] as int? ?? 0,
      status: json['status'] as String? ?? 'Active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'officer_code': officerCode,
      'email': email,
      'phone': phone,
      'avatar_url': avatarUrl,
      'active_inspections_count': activeInspectionsCount,
      'completed_count': completedCount,
      'status': status,
    };
  }
}
