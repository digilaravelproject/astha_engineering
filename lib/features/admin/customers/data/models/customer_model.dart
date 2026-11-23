import '../../domain/entities/customer_entity.dart';

class CustomerModel extends CustomerEntity {
  const CustomerModel({
    required super.id,
    required super.name,
    required super.contactPerson,
    required super.email,
    required super.phone,
    required super.gstNumber,
    required super.address,
    required super.totalSites,
    required super.totalEquipment,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      contactPerson: json['contact_person'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      gstNumber: json['gst_number'] as String? ?? '',
      address: json['address'] as String? ?? '',
      totalSites: json['total_sites'] as int? ?? 0,
      totalEquipment: json['total_equipment'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'contact_person': contactPerson,
      'email': email,
      'phone': phone,
      'gst_number': gstNumber,
      'address': address,
      'total_sites': totalSites,
      'total_equipment': totalEquipment,
    };
  }
}
