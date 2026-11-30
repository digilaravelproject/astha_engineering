import 'package:equatable/equatable.dart';

class CustomerDashboardCountsEntity extends Equatable {
  final int activeSites;
  final int totalSites;
  final int totalEquipment;
  final int operationalEquipment;
  final int maintenanceEquipment;
  final int criticalEquipmentAlerts;
  final int upcomingInspections;
  final int totalCertificates;
  final int upcomingRenewals;
  final int unreadNotifications;

  const CustomerDashboardCountsEntity({
    this.activeSites = 0,
    this.totalSites = 0,
    this.totalEquipment = 0,
    this.operationalEquipment = 0,
    this.maintenanceEquipment = 0,
    this.criticalEquipmentAlerts = 0,
    this.upcomingInspections = 0,
    this.totalCertificates = 0,
    this.upcomingRenewals = 0,
    this.unreadNotifications = 0,
  });

  @override
  List<Object?> get props => [
        activeSites,
        totalSites,
        totalEquipment,
        operationalEquipment,
        maintenanceEquipment,
        criticalEquipmentAlerts,
        upcomingInspections,
        totalCertificates,
        upcomingRenewals,
        unreadNotifications,
      ];
}

class CustomerUpcomingInspectionItemEntity extends Equatable {
  final String id;
  final String title;
  final String subtitle;
  final String status;
  final String? date;
  final Map<String, dynamic>? raw;

  const CustomerUpcomingInspectionItemEntity({
    required this.id,
    required this.title,
    required this.subtitle,
    this.status = 'Scheduled',
    this.date,
    this.raw,
  });

  @override
  List<Object?> get props => [id, title, subtitle, status, date, raw];
}

class CustomerRecentReportItemEntity extends Equatable {
  final String id;
  final String title;
  final String subtitle;
  final String? fileUrl;
  final Map<String, dynamic>? raw;

  const CustomerRecentReportItemEntity({
    required this.id,
    required this.title,
    required this.subtitle,
    this.fileUrl,
    this.raw,
  });

  @override
  List<Object?> get props => [id, title, subtitle, fileUrl, raw];
}

class CustomerDashboardDataEntity extends Equatable {
  final String role;
  final CustomerDashboardCountsEntity counts;
  final List<CustomerUpcomingInspectionItemEntity> upcomingInspections;
  final List<CustomerRecentReportItemEntity> recentReports;

  const CustomerDashboardDataEntity({
    this.role = 'customer',
    this.counts = const CustomerDashboardCountsEntity(),
    this.upcomingInspections = const [],
    this.recentReports = const [],
  });

  @override
  List<Object?> get props => [role, counts, upcomingInspections, recentReports];
}
