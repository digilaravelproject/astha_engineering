import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:astha_engineering/features/admin/customers/domain/entities/customer_entity.dart';
import 'package:astha_engineering/features/admin/customers/domain/repositories/customer_repository.dart';
import 'package:astha_engineering/features/admin/sites/domain/entities/site_entity.dart';
import 'package:astha_engineering/features/admin/sites/domain/repositories/site_repository.dart';
import 'package:astha_engineering/features/admin/equipment/domain/entities/equipment_entity.dart';
import 'package:astha_engineering/features/admin/equipment/domain/repositories/equipment_repository.dart';
import 'package:astha_engineering/features/admin/officers/domain/entities/officer_entity.dart';
import 'package:astha_engineering/features/admin/officers/domain/repositories/officer_repository.dart';
import 'package:astha_engineering/features/admin/inspections/domain/entities/inspection_entity.dart';
import 'package:astha_engineering/features/admin/inspections/domain/repositories/inspection_repository.dart';
import 'package:astha_engineering/features/admin/reports/domain/entities/report_entity.dart';
import 'package:astha_engineering/features/admin/reports/domain/repositories/report_repository.dart';
import 'package:astha_engineering/features/admin/dashboard/domain/entities/dashboard_counts_entity.dart';
import 'package:astha_engineering/features/admin/dashboard/domain/repositories/admin_dashboard_repository.dart';
import 'package:astha_engineering/features/common/notifications/domain/entities/notification_entity.dart';
import 'package:astha_engineering/features/common/notifications/domain/repositories/notification_repository.dart';

// EVENTS
abstract class AdminEvent extends Equatable {
  const AdminEvent();
  @override
  List<Object?> get props => [];
}

class LoadAdminDashboardEvent extends AdminEvent {
  final bool refresh;
  final Completer<void>? completer;

  const LoadAdminDashboardEvent({this.refresh = false, this.completer});

  @override
  List<Object?> get props => [refresh];
}

class CreateCustomerEvent extends AdminEvent {
  final CustomerEntity customer;
  const CreateCustomerEvent(this.customer);
  @override
  List<Object?> get props => [customer];
}

class CreateSiteEvent extends AdminEvent {
  final SiteEntity site;
  const CreateSiteEvent(this.site);
  @override
  List<Object?> get props => [site];
}

class CreateEquipmentEvent extends AdminEvent {
  final EquipmentEntity equipment;
  const CreateEquipmentEvent(this.equipment);
  @override
  List<Object?> get props => [equipment];
}

class CreateOfficerEvent extends AdminEvent {
  final OfficerEntity officer;
  const CreateOfficerEvent(this.officer);
  @override
  List<Object?> get props => [officer];
}

class AssignNewInspectionEvent extends AdminEvent {
  final InspectionEntity inspection;
  const AssignNewInspectionEvent(this.inspection);
  @override
  List<Object?> get props => [inspection];
}

class RescheduleInspectionEvent extends AdminEvent {
  final String inspectionId;
  final String newDate;
  const RescheduleInspectionEvent({required this.inspectionId, required this.newDate});
  @override
  List<Object?> get props => [inspectionId, newDate];
}

// STATES
abstract class AdminState extends Equatable {
  const AdminState();
  @override
  List<Object?> get props => [];
}

class AdminInitialState extends AdminState {}

class AdminLoadingState extends AdminState {}

class AdminLoadedState extends AdminState {
  final DashboardCountsEntity? counts;
  final List<NotificationItemEntity> recentFeed;
  final List<CustomerEntity> customers;
  final List<SiteEntity> sites;
  final List<EquipmentEntity> equipment;
  final List<OfficerEntity> officers;
  final List<InspectionEntity> inspections;
  final List<ReportEntity> reports;
  final List<NotificationItemEntity> notifications;
  final int unreadNotificationsCount;

  const AdminLoadedState({
    this.counts,
    this.recentFeed = const [],
    required this.customers,
    required this.sites,
    required this.equipment,
    required this.officers,
    required this.inspections,
    required this.reports,
    required this.notifications,
    this.unreadNotificationsCount = 0,
  });

  @override
  List<Object?> get props => [
        counts,
        recentFeed,
        customers,
        sites,
        equipment,
        officers,
        inspections,
        reports,
        notifications,
        unreadNotificationsCount,
      ];

  AdminLoadedState copyWith({
    DashboardCountsEntity? counts,
    List<NotificationItemEntity>? recentFeed,
    List<CustomerEntity>? customers,
    List<SiteEntity>? sites,
    List<EquipmentEntity>? equipment,
    List<OfficerEntity>? officers,
    List<InspectionEntity>? inspections,
    List<ReportEntity>? reports,
    List<NotificationItemEntity>? notifications,
    int? unreadNotificationsCount,
  }) {
    return AdminLoadedState(
      counts: counts ?? this.counts,
      recentFeed: recentFeed ?? this.recentFeed,
      customers: customers ?? this.customers,
      sites: sites ?? this.sites,
      equipment: equipment ?? this.equipment,
      officers: officers ?? this.officers,
      inspections: inspections ?? this.inspections,
      reports: reports ?? this.reports,
      notifications: notifications ?? this.notifications,
      unreadNotificationsCount:
          unreadNotificationsCount ?? this.unreadNotificationsCount,
    );
  }
}

class AdminErrorState extends AdminState {
  final String message;
  const AdminErrorState(this.message);
  @override
  List<Object?> get props => [message];
}

// BLOC
class AdminBloc extends Bloc<AdminEvent, AdminState> {
  final AdminDashboardRepository adminDashboardRepository;
  final CustomerRepository customerRepository;
  final SiteRepository siteRepository;
  final EquipmentRepository equipmentRepository;
  final OfficerRepository officerRepository;
  final InspectionRepository inspectionRepository;
  final ReportRepository reportRepository;
  final NotificationRepository notificationRepository;

  AdminBloc({
    required this.adminDashboardRepository,
    required this.customerRepository,
    required this.siteRepository,
    required this.equipmentRepository,
    required this.officerRepository,
    required this.inspectionRepository,
    required this.reportRepository,
    required this.notificationRepository,
  }) : super(AdminInitialState()) {
    on<LoadAdminDashboardEvent>((event, emit) async {
      try {
        if (!event.refresh || state is! AdminLoadedState) {
          emit(AdminLoadingState());
        }
        final dashboardRes = await adminDashboardRepository.getDashboardCounts();
        final customersRes = await customerRepository.getCustomers();
        final sitesRes = await siteRepository.getSites();
        final equipmentRes = await equipmentRepository.getEquipment();
        final officersRes = await officerRepository.getOfficers();
        final inspectionsRes = await inspectionRepository.getInspections();
        final reportsRes = await reportRepository.getReports();
        final notifsRes = await notificationRepository.getNotifications();

        emit(AdminLoadedState(
          counts: dashboardRes.counts,
          recentFeed: dashboardRes.recentFeed,
          customers: customersRes.customers,
          sites: sitesRes.sites,
          equipment: equipmentRes.equipment,
          officers: officersRes.officers,
          inspections: inspectionsRes.inspections,
          reports: reportsRes.reports,
          notifications: notifsRes.notifications,
          unreadNotificationsCount: dashboardRes.counts?.unreadNotifications ?? notifsRes.unreadCount,
        ));
      } catch (e) {
        if (!event.refresh || state is! AdminLoadedState) {
          emit(AdminErrorState(e.toString()));
        }
      } finally {
        if (event.completer?.isCompleted == false) {
          event.completer?.complete();
        }
      }
    });

    on<CreateCustomerEvent>((event, emit) async {
      await customerRepository.addCustomer(event.customer);
      add(LoadAdminDashboardEvent());
    });

    on<CreateSiteEvent>((event, emit) async {
      await siteRepository.addSite(event.site);
      add(LoadAdminDashboardEvent());
    });

    on<CreateEquipmentEvent>((event, emit) async {
      await equipmentRepository.addEquipment(event.equipment);
      add(LoadAdminDashboardEvent());
    });

    on<CreateOfficerEvent>((event, emit) async {
      await officerRepository.addOfficer(event.officer);
      add(LoadAdminDashboardEvent());
    });

    on<AssignNewInspectionEvent>((event, emit) async {
      await inspectionRepository.assignInspection(event.inspection);
      add(LoadAdminDashboardEvent());
    });

    on<RescheduleInspectionEvent>((event, emit) async {
      await inspectionRepository.rescheduleInspection(event.inspectionId, event.newDate);
      add(LoadAdminDashboardEvent());
    });
  }
}
