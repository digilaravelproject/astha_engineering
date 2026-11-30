import '../../domain/entities/dashboard_counts_entity.dart';

class DashboardCountsModel extends DashboardCountsEntity {
  const DashboardCountsModel({
    super.totalCustomers,
    super.activeSites,
    super.totalSites,
    super.totalEquipment,
    super.equipmentAudited,
    super.totalCertificates,
    super.fieldEngineers,
    super.renewalsPending,
    super.totalUsers,
    super.inspections,
    super.unreadNotifications,
  });

  factory DashboardCountsModel.fromJson(Map<String, dynamic> json) {
    return DashboardCountsModel(
      totalCustomers: _parseInt(json['total_customers']),
      activeSites: _parseInt(json['active_sites']),
      totalSites: _parseInt(json['total_sites']),
      totalEquipment: _parseInt(json['total_equipment']),
      equipmentAudited: _parseInt(json['equipment_audited']),
      totalCertificates: _parseInt(json['total_certificates']),
      fieldEngineers: _parseInt(json['field_engineers']),
      renewalsPending: _parseInt(json['renewals_pending']),
      totalUsers: _parseInt(json['total_users']),
      inspections: _parseInt(json['inspections']),
      unreadNotifications: _parseInt(json['unread_notifications']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    return int.tryParse(value.toString()) ?? 0;
  }
}
