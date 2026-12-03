import '../../domain/entities/customer_dashboard_entity.dart';

class CustomerDashboardCountsModel extends CustomerDashboardCountsEntity {
  const CustomerDashboardCountsModel({
    super.activeSites,
    super.totalSites,
    super.totalEquipment,
    super.operationalEquipment,
    super.maintenanceEquipment,
    super.criticalEquipmentAlerts,
    super.upcomingInspections,
    super.totalCertificates,
    super.upcomingRenewals,
    super.unreadNotifications,
  });

  factory CustomerDashboardCountsModel.fromJson(Map<String, dynamic> json) {
    return CustomerDashboardCountsModel(
      activeSites: _parseInt(json['active_sites']),
      totalSites: _parseInt(json['total_sites']),
      totalEquipment: _parseInt(json['total_equipment']),
      operationalEquipment: _parseInt(json['operational_equipment']),
      maintenanceEquipment: _parseInt(json['maintenance_equipment']),
      criticalEquipmentAlerts: _parseInt(json['critical_equipment_alerts']),
      upcomingInspections: _parseInt(json['upcoming_inspections']),
      totalCertificates: _parseInt(json['total_certificates']),
      upcomingRenewals: _parseInt(json['upcoming_renewals']),
      unreadNotifications: _parseInt(json['unread_notifications']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    return int.tryParse(value.toString()) ?? 0;
  }
}

class CustomerUpcomingInspectionItemModel
    extends CustomerUpcomingInspectionItemEntity {
  const CustomerUpcomingInspectionItemModel({
    required super.id,
    required super.title,
    required super.subtitle,
    super.status,
    super.date,
    super.raw,
  });

  factory CustomerUpcomingInspectionItemModel.fromJson(
      Map<String, dynamic> json) {
    final eqMap = json['equipment'] is Map ? json['equipment'] as Map : null;
    final siteMap = json['site'] is Map ? json['site'] as Map : null;

    final eqName = (eqMap?['name'] ?? json['equipment_name'] ?? '').toString();
    final inspNo = (json['inspection_number'] ?? '').toString();
    final title = (json['title'] ??
            (eqName.isNotEmpty
                ? eqName
                : (inspNo.isNotEmpty ? inspNo : 'Inspection')))
        .toString();

    final siteName =
        (siteMap?['site_name'] ?? json['site_name'] ?? json['location'] ?? '')
            .toString();
    final rawDate =
        (json['date'] ?? json['scheduled_date'] ?? json['scheduled_at'] ?? '')
            .toString();
    final dt = DateTime.tryParse(rawDate)?.toLocal();
    final dateStr = dt != null
        ? '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}'
        : rawDate;

    final subtitle = (json['subtitle'] ??
            [siteName, dateStr].where((s) => s.isNotEmpty).join(' • '))
        .toString();

    final rawStatus = (json['status'] ?? 'Scheduled').toString();
    final formattedStatus = rawStatus
        .replaceAll('_', ' ')
        .split(' ')
        .map((w) =>
            w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
        .join(' ');

    return CustomerUpcomingInspectionItemModel(
      id: (json['id'] ?? '').toString(),
      title: title,
      subtitle: subtitle,
      status: formattedStatus,
      date: dateStr,
      raw: json,
    );
  }
}

class CustomerRecentReportItemModel extends CustomerRecentReportItemEntity {
  const CustomerRecentReportItemModel({
    required super.id,
    required super.title,
    required super.subtitle,
    super.fileUrl,
    super.raw,
  });

  factory CustomerRecentReportItemModel.fromJson(Map<String, dynamic> json) {
    final certNo =
        (json['certificate_number'] ?? json['report_number'] ?? '').toString();
    final rawDate =
        (json['issued_at'] ?? json['date'] ?? json['created_at'] ?? '')
            .toString();
    final dt = DateTime.tryParse(rawDate)?.toLocal();
    final dateStr = dt != null
        ? '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}'
        : rawDate;
    final subtitle = (json['subtitle'] ??
            [certNo, dateStr].where((s) => s.isNotEmpty).join(' • '))
        .toString();

    return CustomerRecentReportItemModel(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ??
              json['report_title'] ??
              json['report_number'] ??
              'Audit Report')
          .toString(),
      subtitle: subtitle,
      fileUrl: (json['file_url'] ??
              json['pdf_url'] ??
              json['download_url'])
          ?.toString(),
      raw: json,
    );
  }
}

class CustomerDashboardDataModel extends CustomerDashboardDataEntity {
  const CustomerDashboardDataModel({
    super.role,
    super.counts,
    super.upcomingInspections,
    super.recentReports,
  });

  factory CustomerDashboardDataModel.fromJson(Map<String, dynamic> json) {
    final countsJson = json['counts'] is Map
        ? Map<String, dynamic>.from(json['counts'] as Map)
        : <String, dynamic>{};
    final upcomingList = json['upcoming_inspections'] as List<dynamic>? ?? [];
    final reportsList = json['recent_reports'] as List<dynamic>? ?? [];

    return CustomerDashboardDataModel(
      role: (json['role'] ?? 'customer').toString(),
      counts: CustomerDashboardCountsModel.fromJson(countsJson),
      upcomingInspections: upcomingList
          .whereType<Map>()
          .map((e) => CustomerUpcomingInspectionItemModel.fromJson(
              Map<String, dynamic>.from(e)))
          .toList(),
      recentReports: reportsList
          .whereType<Map>()
          .map((e) => CustomerRecentReportItemModel.fromJson(
              Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}
