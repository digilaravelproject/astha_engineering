import 'package:equatable/equatable.dart';

class DashboardCountsEntity extends Equatable {
  final int totalCustomers;
  final int activeSites;
  final int totalSites;
  final int totalEquipment;
  final int equipmentAudited;
  final int totalCertificates;
  final int fieldEngineers;
  final int renewalsPending;
  final int totalUsers;
  final int inspections;
  final int unreadNotifications;
  final int newCustomersThisMonth;
  final int activeOfficersToday;
  final int pendingInspections;
  final int inProgressInspections;
  final int completedInspections;
  final int overdueInspections;
  final int onTimeCompletionRate;
  final int renewalsDue;

  const DashboardCountsEntity({
    this.totalCustomers = 0,
    this.activeSites = 0,
    this.totalSites = 0,
    this.totalEquipment = 0,
    this.equipmentAudited = 0,
    this.totalCertificates = 0,
    this.fieldEngineers = 0,
    this.renewalsPending = 0,
    this.totalUsers = 0,
    this.inspections = 0,
    this.unreadNotifications = 0,
    this.newCustomersThisMonth = 0,
    this.activeOfficersToday = 0,
    this.pendingInspections = 0,
    this.inProgressInspections = 0,
    this.completedInspections = 0,
    this.overdueInspections = 0,
    this.onTimeCompletionRate = 0,
    this.renewalsDue = 0,
  });

  @override
  List<Object?> get props => [
        totalCustomers,
        activeSites,
        totalSites,
        totalEquipment,
        equipmentAudited,
        totalCertificates,
        fieldEngineers,
        renewalsPending,
        totalUsers,
        inspections,
        unreadNotifications,
        newCustomersThisMonth,
        activeOfficersToday,
        pendingInspections,
        inProgressInspections,
        completedInspections,
        overdueInspections,
        onTimeCompletionRate,
        renewalsDue,
      ];
}
