import 'package:equatable/equatable.dart';

class OfficerDashboardCountsEntity extends Equatable {
  final int todaysVisits;
  final int pending;
  final int inProgress;
  final int completedThisMonth;
  final int upcomingNext7Days;
  final int pendingInspections;
  final int assignedSites;
  final int completedToday;
  final int upcomingRenewals;
  final int unreadNotifications;

  const OfficerDashboardCountsEntity({
    this.todaysVisits = 0,
    this.pending = 0,
    this.inProgress = 0,
    this.completedThisMonth = 0,
    this.upcomingNext7Days = 0,
    this.pendingInspections = 0,
    this.assignedSites = 0,
    this.completedToday = 0,
    this.upcomingRenewals = 0,
    this.unreadNotifications = 0,
  });

  @override
  List<Object?> get props => [
        todaysVisits,
        pending,
        inProgress,
        completedThisMonth,
        upcomingNext7Days,
        pendingInspections,
        assignedSites,
        completedToday,
        upcomingRenewals,
        unreadNotifications,
      ];
}

class OfficerDashboardNextVisitEntity extends Equatable {
  final String id;
  final String title;
  final String subtitle;
  final String scheduledTime;
  final String siteName;
  final String status;

  const OfficerDashboardNextVisitEntity({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.scheduledTime,
    required this.siteName,
    required this.status,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        subtitle,
        scheduledTime,
        siteName,
        status,
      ];
}

class OfficerDashboardAssignmentEntity extends Equatable {
  final String id;
  final String title;
  final String subtitle;
  final String siteName;
  final String equipmentName;
  final String status;
  final DateTime? scheduledDate;

  const OfficerDashboardAssignmentEntity({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.siteName,
    required this.equipmentName,
    required this.status,
    this.scheduledDate,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        subtitle,
        siteName,
        equipmentName,
        status,
        scheduledDate,
      ];
}

class OfficerDashboardReportEntity extends Equatable {
  final String id;
  final String reportCode;
  final String title;
  final String subtitle;
  final String status;
  final String date;

  const OfficerDashboardReportEntity({
    required this.id,
    required this.reportCode,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.date,
  });

  @override
  List<Object?> get props => [
        id,
        reportCode,
        title,
        subtitle,
        status,
        date,
      ];
}

class OfficerDashboardDataEntity extends Equatable {
  final String role;
  final OfficerDashboardCountsEntity counts;
  final OfficerDashboardNextVisitEntity? nextVisit;
  final List<OfficerDashboardAssignmentEntity> recentAssignments;
  final List<OfficerDashboardReportEntity> recentReports;

  const OfficerDashboardDataEntity({
    this.role = 'inspector',
    this.counts = const OfficerDashboardCountsEntity(),
    this.nextVisit,
    this.recentAssignments = const [],
    this.recentReports = const [],
  });

  @override
  List<Object?> get props => [
        role,
        counts,
        nextVisit,
        recentAssignments,
        recentReports,
      ];
}
