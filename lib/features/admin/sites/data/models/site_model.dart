import '../../domain/entities/site_entity.dart';

class SiteModel extends SiteEntity {
  const SiteModel({
    required super.id,
    required super.name,
    required super.customerId,
    required super.customerName,
    required super.address,
    required super.state,
    required super.totalEquipment,
    super.status,
    super.latitude,
    super.longitude,
  });

  factory SiteModel.fromJson(Map<String, dynamic> json) {
    return SiteModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      customerId: json['customer_id'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      state: json['state'] as String? ?? '',
      totalEquipment: json['total_equipment'] as int? ?? 0,
      status: json['status'] as String? ?? 'Active',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'customer_id': customerId,
      'customer_name': customerName,
      'address': address,
      'state': state,
      'total_equipment': totalEquipment,
      'status': status,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
