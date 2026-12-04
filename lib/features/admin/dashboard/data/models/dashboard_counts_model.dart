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
    super.newCustomersThisMonth,
    super.activeOfficersToday,
    super.pendingInspections,
    super.inProgressInspections,
    super.completedInspections,
    super.overdueInspections,
    super.onTimeCompletionRate,
    super.renewalsDue,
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
      newCustomersThisMonth: _parseInt(json['new_customers_this_month']),
      activeOfficersToday: _parseInt(json['active_officers_today']),
      pendingInspections: _parseInt(json['pending_inspections']),
      inProgressInspections: _parseInt(
        json['in_progress_inspections'] ?? json['in_progress'],
      ),
      completedInspections: _parseInt(json['completed_inspections']),
      overdueInspections: _parseInt(json['overdue_inspections']),
      onTimeCompletionRate: _parseInt(json['on_time_completion_rate']),
      renewalsDue: _parseInt(json['renewals_due']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    return int.tryParse(value.toString()) ?? 0;
  }
}
