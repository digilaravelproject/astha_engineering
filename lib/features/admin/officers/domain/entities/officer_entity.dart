import 'package:equatable/equatable.dart';

class OfficerEntity extends Equatable {
  final String id;
  final String name;
  final String officerCode;
  final String email;
  final String phone;
  final String? avatarUrl;
  final int activeInspectionsCount;
  final int completedCount;
  final String status; // Active, On Leave, Inactive

  const OfficerEntity({
    required this.id,
    required this.name,
    required this.officerCode,
    required this.email,
    required this.phone,
    this.avatarUrl,
    required this.activeInspectionsCount,
    required this.completedCount,
    this.status = 'Active',
  });

  @override
  List<Object?> get props => [
        id,
        name,
        officerCode,
        email,
        phone,
        avatarUrl,
        activeInspectionsCount,
        completedCount,
        status,
      ];
}
