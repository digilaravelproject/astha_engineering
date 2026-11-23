import 'package:equatable/equatable.dart';

class SiteEntity extends Equatable {
  final String id;
  final String name;
  final String customerId;
  final String customerName;
  final String address;
  final String state;
  final int totalEquipment;
  final String status;
  final double latitude;
  final double longitude;

  const SiteEntity({
    required this.id,
    required this.name,
    required this.customerId,
    required this.customerName,
    required this.address,
    required this.state,
    required this.totalEquipment,
    this.status = 'Active',
    this.latitude = 0.0,
    this.longitude = 0.0,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        customerId,
        customerName,
        address,
        state,
        totalEquipment,
        status,
        latitude,
        longitude,
      ];
}
