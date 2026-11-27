import 'package:equatable/equatable.dart';

class CustomerEntity extends Equatable {
  final String id;
  final String? adminId;
  final String name;
  final String contactPerson;
  final String email;
  final String phone;
  final String gstNumber;
  final String address;
  final String pincode;
  final String? logoPath;
  final String? logoUrl;
  final int totalSites;
  final int totalEquipment;
  final String status;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const CustomerEntity({
    required this.id,
    this.adminId,
    required this.name,
    required this.contactPerson,
    required this.email,
    required this.phone,
    this.gstNumber = '',
    required this.address,
    this.pincode = '',
    this.logoPath,
    this.logoUrl,
    this.totalSites = 0,
    this.totalEquipment = 0,
    this.status = 'active',
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  String get statusLabel => isActive ? 'Active' : 'Inactive';
  String get apiStatus => isActive ? 'active' : 'inactive';

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'CU';
    if (parts.length == 1) {
      return parts.first.length >= 2
          ? parts.first.substring(0, 2).toUpperCase()
          : parts.first.toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  CustomerEntity copyWith({
    String? id,
    String? adminId,
    String? name,
    String? contactPerson,
    String? email,
    String? phone,
    String? gstNumber,
    String? address,
    String? pincode,
    String? logoPath,
    String? logoUrl,
    int? totalSites,
    int? totalEquipment,
    String? status,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    final resolvedActive = isActive ?? this.isActive;
    return CustomerEntity(
      id: id ?? this.id,
      adminId: adminId ?? this.adminId,
      name: name ?? this.name,
      contactPerson: contactPerson ?? this.contactPerson,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      gstNumber: gstNumber ?? this.gstNumber,
      address: address ?? this.address,
      pincode: pincode ?? this.pincode,
      logoPath: logoPath ?? this.logoPath,
      logoUrl: logoUrl ?? this.logoUrl,
      totalSites: totalSites ?? this.totalSites,
      totalEquipment: totalEquipment ?? this.totalEquipment,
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
        contactPerson,
        email,
        phone,
        gstNumber,
        address,
        pincode,
        logoPath,
        logoUrl,
        totalSites,
        totalEquipment,
        status,
        isActive,
        createdAt,
        updatedAt,
      ];
}
