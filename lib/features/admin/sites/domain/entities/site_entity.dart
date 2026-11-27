import 'package:equatable/equatable.dart';
import 'package:astha_engineering/features/admin/customers/domain/entities/customer_entity.dart';

class SiteEntity extends Equatable {
  final String id;
  final String name;
  final String customerId;
  final String customerName;
  final CustomerEntity? customer;
  final String stateId;
  final String state;
  final String address;
  final int totalEquipment;
  final String email;
  final String phone;
  final String additionalContactDetails;
  final String status;
  final bool isActive;
  final double? latitude;
  final double? longitude;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const SiteEntity({
    required this.id,
    required this.name,
    required this.customerId,
    required this.customerName,
    this.customer,
    this.stateId = '',
    required this.state,
    required this.address,
    this.totalEquipment = 0,
    this.email = '',
    this.phone = '',
    this.additionalContactDetails = '',
    this.status = 'active',
    this.isActive = true,
    this.latitude,
    this.longitude,
    this.createdAt,
    this.updatedAt,
  });

  String get statusLabel => isActive ? 'Active' : 'Inactive';
  String get apiStatus => isActive ? 'active' : 'inactive';

  SiteEntity copyWith({
    String? id,
    String? name,
    String? customerId,
    String? customerName,
    CustomerEntity? customer,
    String? stateId,
    String? state,
    String? address,
    int? totalEquipment,
    String? email,
    String? phone,
    String? additionalContactDetails,
    String? status,
    bool? isActive,
    double? latitude,
    double? longitude,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    final resolvedActive = isActive ?? this.isActive;
    return SiteEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customer: customer ?? this.customer,
      stateId: stateId ?? this.stateId,
      state: state ?? this.state,
      address: address ?? this.address,
      totalEquipment: totalEquipment ?? this.totalEquipment,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      additionalContactDetails:
          additionalContactDetails ?? this.additionalContactDetails,
      status: status ?? (resolvedActive ? 'active' : 'inactive'),
      isActive: resolvedActive,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        customerId,
        customerName,
        customer,
        stateId,
        state,
        address,
        totalEquipment,
        email,
        phone,
        additionalContactDetails,
        status,
        isActive,
        latitude,
        longitude,
        createdAt,
        updatedAt,
      ];
}
