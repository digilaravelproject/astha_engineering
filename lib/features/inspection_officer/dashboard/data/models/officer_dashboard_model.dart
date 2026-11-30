import '../../domain/entities/officer_dashboard_entity.dart';

class OfficerDashboardCountsModel extends OfficerDashboardCountsEntity {
  const OfficerDashboardCountsModel({
    super.todaysVisits,
    super.pending,
    super.completedThisMonth,
    super.upcomingNext7Days,
    super.pendingInspections,
    super.assignedSites,
    super.completedToday,
    super.upcomingRenewals,
    super.unreadNotifications,
  });

  factory OfficerDashboardCountsModel.fromJson(Map<String, dynamic> json) {
    return OfficerDashboardCountsModel(
      todaysVisits: _parseInt(json['todays_visits']),
      pending: _parseInt(json['pending']),
      completedThisMonth: _parseInt(json['completed_this_month']),
      upcomingNext7Days: _parseInt(json['upcoming_next_7_days']),
      pendingInspections: _parseInt(json['pending_inspections']),
      assignedSites: _parseInt(json['assigned_sites']),
      completedToday: _parseInt(json['completed_today']),
      upcomingRenewals: _parseInt(json['upcoming_renewals']),
      unreadNotifications: _parseInt(json['unread_notifications']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}

class OfficerDashboardNextVisitModel extends OfficerDashboardNextVisitEntity {
  const OfficerDashboardNextVisitModel({
    required super.id,
    required super.title,
    required super.subtitle,
    required super.scheduledTime,
    required super.siteName,
    required super.status,
  });

  factory OfficerDashboardNextVisitModel.fromJson(Map<String, dynamic> json) {
    return OfficerDashboardNextVisitModel(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? json['equipment_name'] ?? json['name'] ?? 'Visit').toString(),
      subtitle: (json['subtitle'] ?? json['site_name'] ?? '').toString(),
      scheduledTime: (json['scheduled_time'] ?? json['time'] ?? json['scheduled_date'] ?? '').toString(),
      siteName: (json['site_name'] ?? '').toString(),
      status: (json['status'] ?? 'Scheduled').toString(),
    );
  }
}

class OfficerDashboardAssignmentModel extends OfficerDashboardAssignmentEntity {
  const OfficerDashboardAssignmentModel({
    required super.id,
    required super.title,
    required super.subtitle,
    required super.siteName,
    required super.equipmentName,
    required super.status,
    super.scheduledDate,
  });

  factory OfficerDashboardAssignmentModel.fromJson(Map<String, dynamic> json) {
    return OfficerDashboardAssignmentModel(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? json['equipment_name'] ?? 'Inspection').toString(),
      subtitle: (json['subtitle'] ?? json['site_name'] ?? '').toString(),
      siteName: (json['site_name'] ?? '').toString(),
      equipmentName: (json['equipment_name'] ?? '').toString(),
      status: (json['status'] ?? 'Pending').toString(),
      scheduledDate: json['scheduled_date'] != null
          ? DateTime.tryParse(json['scheduled_date'].toString())
          : null,
    );
  }
}

class OfficerDashboardReportModel extends OfficerDashboardReportEntity {
  const OfficerDashboardReportModel({
    required super.id,
    required super.reportCode,
    required super.title,
    required super.subtitle,
    required super.status,
    required super.date,
  });

  factory OfficerDashboardReportModel.fromJson(Map<String, dynamic> json) {
    return OfficerDashboardReportModel(
      id: (json['id'] ?? '').toString(),
      reportCode: (json['report_code'] ?? json['code'] ?? 'RPT').toString(),
      title: (json['title'] ?? json['equipment_name'] ?? 'Inspection Report').toString(),
      subtitle: (json['subtitle'] ?? json['site_name'] ?? '').toString(),
      status: (json['status'] ?? 'Completed').toString(),
      date: (json['date'] ?? json['created_at'] ?? '').toString(),
    );
  }
}

class OfficerDashboardDataModel extends OfficerDashboardDataEntity {
  const OfficerDashboardDataModel({
    super.role,
    super.counts,
    super.nextVisit,
    super.recentAssignments,
    super.recentReports,
  });

  factory OfficerDashboardDataModel.fromJson(Map<String, dynamic> json) {
    final countsMap = json['counts'] is Map
        ? Map<String, dynamic>.from(json['counts'] as Map)
        : null;

    final nextVisitMap = json['next_visit'] is Map
        ? Map<String, dynamic>.from(json['next_visit'] as Map)
        : null;

    final assignmentsList = json['recent_assignments'] is List
        ? (json['recent_assignments'] as List)
            .whereType<Map>()
            .map((e) => OfficerDashboardAssignmentModel.fromJson(
                Map<String, dynamic>.from(e)))
            .toList()
        : <OfficerDashboardAssignmentModel>[];

    final reportsList = json['recent_reports'] is List
        ? (json['recent_reports'] as List)
            .whereType<Map>()
            .map((e) => OfficerDashboardReportModel.fromJson(
                Map<String, dynamic>.from(e)))
            .toList()
        : <OfficerDashboardReportModel>[];

    return OfficerDashboardDataModel(
      role: (json['role'] ?? 'inspector').toString(),
      counts: countsMap != null
          ? OfficerDashboardCountsModel.fromJson(countsMap)
          : const OfficerDashboardCountsModel(),
      nextVisit: nextVisitMap != null
          ? OfficerDashboardNextVisitModel.fromJson(nextVisitMap)
          : null,
      recentAssignments: assignmentsList,
      recentReports: reportsList,
    );
  }
}
