import 'package:equatable/equatable.dart';

class CustomerEntity extends Equatable {
  final String id;
  final String name;
  final String contactPerson;
  final String email;
  final String phone;
  final String gstNumber;
  final String address;
  final int totalSites;
  final int totalEquipment;

  const CustomerEntity({
    required this.id,
    required this.name,
    required this.contactPerson,
    required this.email,
    required this.phone,
    required this.gstNumber,
    required this.address,
    required this.totalSites,
    required this.totalEquipment,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        contactPerson,
        email,
        phone,
        gstNumber,
        address,
        totalSites,
        totalEquipment,
      ];
}
