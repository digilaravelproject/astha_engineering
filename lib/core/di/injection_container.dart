import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/api_client.dart';
import '../network/network_info.dart';
import '../services/analytics_service.dart';
import '../services/file_upload_service.dart';
import '../services/local_storage_service.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';
import '../services/pdf_service.dart';

// Common / Auth
import '../../features/common/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/common/auth/data/repositories/auth_repository_impl.dart';
import '../../features/common/auth/domain/repositories/auth_repository.dart';
import '../../features/common/auth/domain/usecases/auth_usecases.dart';
import '../../features/common/auth/presentation/bloc/auth_bloc.dart';
import '../../features/common/equipment_templates/data/datasources/equipment_template_local_datasource.dart';
import '../../features/common/equipment_templates/data/datasources/equipment_template_remote_datasource.dart';
import '../../features/common/equipment_templates/data/repositories/equipment_template_repository_impl.dart';
import '../../features/common/equipment_templates/domain/repositories/equipment_template_repository.dart';
import '../../features/common/equipment_templates/domain/usecases/get_equipment_templates_usecase.dart';

// Admin Modular Slices
import '../../features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';
import '../../features/admin/dashboard/data/datasources/admin_dashboard_remote_datasource.dart';
import '../../features/admin/dashboard/data/repositories/admin_dashboard_repository_impl.dart';
import '../../features/admin/dashboard/domain/repositories/admin_dashboard_repository.dart';

import '../../features/admin/customers/data/datasources/customer_remote_datasource.dart';
import '../../features/admin/customers/data/repositories/customer_repository_impl.dart';
import '../../features/admin/customers/domain/repositories/customer_repository.dart';
import '../../features/admin/customers/domain/usecases/customer_usecases.dart';
import '../../features/admin/customers/presentation/bloc/customer_bloc.dart';

import '../../features/admin/sites/data/datasources/site_remote_datasource.dart';
import '../../features/admin/sites/data/repositories/site_repository_impl.dart';
import '../../features/admin/sites/domain/repositories/site_repository.dart';
import '../../features/admin/sites/domain/usecases/site_usecases.dart';
import '../../features/admin/sites/presentation/bloc/site_bloc.dart';

import '../../features/admin/equipment/data/datasources/equipment_remote_datasource.dart';
import '../../features/admin/equipment/data/repositories/equipment_repository_impl.dart';
import '../../features/admin/equipment/domain/repositories/equipment_repository.dart';
import '../../features/admin/equipment/domain/usecases/equipment_usecases.dart';
import '../../features/admin/equipment/presentation/bloc/equipment_bloc.dart';
import '../../features/inspection_officer/assigned_inspections/data/datasources/assigned_inspections_remote_datasource.dart';
import '../../features/inspection_officer/assigned_inspections/data/repositories/assigned_inspections_repository_impl.dart';
import '../../features/inspection_officer/assigned_inspections/domain/repositories/assigned_inspections_repository.dart';
import '../../features/inspection_officer/assigned_inspections/domain/usecases/get_assigned_inspections_usecase.dart';
import '../../features/inspection_officer/assigned_inspections/presentation/bloc/assigned_inspections_bloc.dart';

import '../../features/admin/officers/data/datasources/officer_remote_datasource.dart';
import '../../features/admin/officers/data/repositories/officer_repository_impl.dart';
import '../../features/admin/officers/domain/repositories/officer_repository.dart';
import '../../features/admin/officers/domain/usecases/officer_usecases.dart';
import '../../features/admin/officers/presentation/bloc/officer_bloc.dart';

import '../../features/admin/inspections/data/datasources/inspection_remote_datasource.dart';
import '../../features/admin/inspections/data/repositories/inspection_repository_impl.dart';
import '../../features/admin/inspections/domain/repositories/inspection_repository.dart';
import '../../features/admin/inspections/domain/usecases/inspection_usecases.dart';

import '../../features/admin/reports/data/datasources/report_remote_datasource.dart';
import '../../features/admin/reports/data/repositories/report_repository_impl.dart';
import '../../features/admin/reports/domain/repositories/report_repository.dart';
import '../../features/admin/reports/domain/usecases/report_usecases.dart';

import '../../features/common/notifications/data/datasources/notification_remote_datasource.dart';
import '../../features/common/notifications/data/repositories/notification_repository_impl.dart';
import '../../features/common/notifications/domain/repositories/notification_repository.dart';
import '../../features/common/notifications/domain/usecases/notification_usecases.dart';
import '../../features/common/notifications/presentation/bloc/notification_bloc.dart';

// Customer Modular Slices
import '../../features/customer/dashboard/data/datasources/customer_dashboard_remote_datasource.dart';
import '../../features/customer/dashboard/data/repositories/customer_dashboard_repository_impl.dart';
import '../../features/customer/dashboard/domain/repositories/customer_dashboard_repository.dart';
import '../../features/customer/dashboard/domain/usecases/get_customer_dashboard_usecase.dart';
import '../../features/customer/dashboard/presentation/bloc/customer_dashboard_bloc.dart';

import '../../features/customer/sites/data/datasources/customer_sites_remote_datasource.dart';
import '../../features/customer/sites/data/repositories/customer_sites_repository_impl.dart';
import '../../features/customer/sites/domain/repositories/customer_sites_repository.dart';
import '../../features/customer/sites/domain/usecases/customer_sites_usecases.dart';
import '../../features/customer/sites/presentation/bloc/customer_sites_bloc.dart';

// Officer Modular Slices
import '../../features/inspection_officer/dashboard/data/datasources/officer_dashboard_remote_datasource.dart';
import '../../features/inspection_officer/dashboard/data/repositories/officer_dashboard_repository_impl.dart';
import '../../features/inspection_officer/dashboard/domain/repositories/officer_dashboard_repository.dart';
import '../../features/inspection_officer/dashboard/domain/usecases/get_officer_dashboard_usecase.dart';
import '../../features/inspection_officer/dashboard/presentation/bloc/officer_dashboard_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);

  // Core Services & Network
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl());
  sl.registerLazySingleton<ApiClient>(() => ApiClient());
  sl.registerLazySingleton<LocalStorageService>(() => LocalStorageService(sharedPreferences: sl()));
  sl.registerLazySingleton<NotificationService>(() => NotificationService());
  sl.registerLazySingleton<FileUploadService>(() => FileUploadService());
  sl.registerLazySingleton<PdfService>(() => PdfService());
  sl.registerLazySingleton<LocationService>(() => LocationService());
  sl.registerLazySingleton<AnalyticsService>(() => AnalyticsService());

  // ------------------ Common / Auth Feature ------------------
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localStorageService: sl(),
      apiClient: sl(),
    ),
  );
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => RegisterAdminUseCase(sl()));
  sl.registerLazySingleton(() => ForgotPasswordUseCase(sl()));
  sl.registerLazySingleton(() => VerifyOtpUseCase(sl()));
  sl.registerLazySingleton(() => ResendPasswordOtpUseCase(sl()));
  sl.registerLazySingleton(() => ResetPasswordUseCase(sl()));
  sl.registerLazySingleton(() => SendEmailLoginOtpUseCase(sl()));
  sl.registerLazySingleton(() => VerifyEmailLoginOtpUseCase(sl()));
  sl.registerLazySingleton(() => ResendEmailLoginOtpUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));
  sl.registerLazySingleton(() => FetchProfileUseCase(sl()));
  sl.registerLazySingleton(() => UpdateProfileUseCase(sl()));
  sl.registerLazySingleton(() => UpdatePreferencesUseCase(sl()));
  sl.registerLazySingleton(() => UpdatePasswordUseCase(sl()));

  sl.registerFactory(
    () => AuthBloc(
      loginUseCase: sl(),
      registerAdminUseCase: sl(),
      forgotPasswordUseCase: sl(),
      verifyOtpUseCase: sl(),
      resendPasswordOtpUseCase: sl(),
      resetPasswordUseCase: sl(),
      sendEmailLoginOtpUseCase: sl(),
      verifyEmailLoginOtpUseCase: sl(),
      resendEmailLoginOtpUseCase: sl(),
      logoutUseCase: sl(),
      getCurrentUserUseCase: sl(),
      fetchProfileUseCase: sl(),
      updateProfileUseCase: sl(),
      updatePreferencesUseCase: sl(),
      updatePasswordUseCase: sl(),
    ),
  );

  // ------------------ Admin Dashboard Slice ------------------
  sl.registerLazySingleton<AdminDashboardRemoteDataSource>(
    () => AdminDashboardRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<AdminDashboardRepository>(
    () => AdminDashboardRepositoryImpl(remoteDataSource: sl()),
  );

  // ------------------ Admin Dashboard Bloc ------------------
  sl.registerFactory(
    () => AdminBloc(
      adminDashboardRepository: sl(),
      customerRepository: sl(),
      siteRepository: sl(),
      equipmentRepository: sl(),
      officerRepository: sl(),
      inspectionRepository: sl(),
      reportRepository: sl(),
      notificationRepository: sl(),
    ),
  );

  // ------------------ Admin Customers Slice ------------------
  sl.registerLazySingleton<CustomerRemoteDataSource>(
    () => CustomerRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<CustomerRepository>(
    () => CustomerRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetCustomersUseCase(sl()));
  sl.registerLazySingleton(() => SearchCustomersUseCase(sl()));
  sl.registerLazySingleton(() => GetCustomerByIdUseCase(sl()));
  sl.registerLazySingleton(() => GetCustomerSitesUseCase(sl()));
  sl.registerLazySingleton(() => AddCustomerUseCase(sl()));
  sl.registerLazySingleton(() => UpdateCustomerUseCase(sl()));
  sl.registerLazySingleton(() => DeleteCustomerUseCase(sl()));
  sl.registerFactory(
    () => CustomerBloc(
      getCustomersUseCase: sl(),
      searchCustomersUseCase: sl(),
      getCustomerByIdUseCase: sl(),
      getCustomerSitesUseCase: sl(),
      addCustomerUseCase: sl(),
      updateCustomerUseCase: sl(),
      deleteCustomerUseCase: sl(),
    ),
  );

  // ------------------ Admin Sites Slice ------------------
  sl.registerLazySingleton<SiteRemoteDataSource>(
    () => SiteRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<SiteRepository>(
    () => SiteRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetSitesUseCase(sl()));
  sl.registerLazySingleton(() => SearchSitesUseCase(sl()));
  sl.registerLazySingleton(() => GetSiteByIdUseCase(sl()));
  sl.registerLazySingleton(() => AddSiteUseCase(sl()));
  sl.registerLazySingleton(() => UpdateSiteUseCase(sl()));
  sl.registerLazySingleton(() => DeleteSiteUseCase(sl()));
  sl.registerLazySingleton(() => GetStatesUseCase(sl()));
  sl.registerFactory(
    () => SiteBloc(
      getSitesUseCase: sl(),
      searchSitesUseCase: sl(),
      getSiteByIdUseCase: sl(),
      addSiteUseCase: sl(),
      updateSiteUseCase: sl(),
      deleteSiteUseCase: sl(),
      getStatesUseCase: sl(),
      getCustomersUseCase: sl(),
    ),
  );

  // ------------------ Admin Equipment Slice ------------------
  sl.registerLazySingleton<EquipmentRemoteDataSource>(
    () => EquipmentRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<EquipmentRepository>(
    () => EquipmentRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetEquipmentUseCase(sl()));
  sl.registerLazySingleton(() => GetEquipmentByIdUseCase(sl()));
  sl.registerLazySingleton(() => AddEquipmentUseCase(sl()));
  sl.registerLazySingleton(() => UpdateEquipmentUseCase(sl()));
  sl.registerLazySingleton(() => DeleteEquipmentUseCase(sl()));
  sl.registerFactory(
    () => EquipmentBloc(
      getEquipmentUseCase: sl(),
      getEquipmentByIdUseCase: sl(),
      addEquipmentUseCase: sl(),
      updateEquipmentUseCase: sl(),
      deleteEquipmentUseCase: sl(),
    ),
  );

  // ------------------ Admin Officers Slice ------------------
  sl.registerLazySingleton<OfficerRemoteDataSource>(
    () => OfficerRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<OfficerRepository>(
    () => OfficerRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetOfficersUseCase(sl()));
  sl.registerLazySingleton(() => SearchOfficersUseCase(sl()));
  sl.registerLazySingleton(() => GetOfficerByIdUseCase(sl()));
  sl.registerLazySingleton(() => AddOfficerUseCase(sl()));
  sl.registerLazySingleton(() => UpdateOfficerUseCase(sl()));
  sl.registerLazySingleton(() => UpdateOfficerImageUseCase(sl()));
  sl.registerLazySingleton(() => DeleteOfficerUseCase(sl()));
  sl.registerFactory(
    () => OfficerBloc(
      getOfficersUseCase: sl(),
      searchOfficersUseCase: sl(),
      getOfficerByIdUseCase: sl(),
      addOfficerUseCase: sl(),
      updateOfficerUseCase: sl(),
      updateOfficerImageUseCase: sl(),
      deleteOfficerUseCase: sl(),
    ),
  );

  // ------------------ Admin Inspections Slice ------------------
  sl.registerLazySingleton<InspectionRemoteDataSource>(
    () => InspectionRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<InspectionRepository>(() => InspectionRepositoryImpl(remoteDataSource: sl()));
  sl.registerLazySingleton(() => GetInspectionsUseCase(sl()));
  sl.registerLazySingleton(() => AssignInspectionUseCase(sl()));
  sl.registerLazySingleton(() => RescheduleInspectionUseCase(sl()));

  // ------------------ Admin Reports Slice ------------------
  sl.registerLazySingleton<ReportRemoteDataSource>(() => ReportRemoteDataSourceImpl());
  sl.registerLazySingleton<ReportRepository>(() => ReportRepositoryImpl(remoteDataSource: sl()));
  sl.registerLazySingleton(() => GetReportsUseCase(sl()));

  // ------------------ Admin Notifications Slice ------------------
  sl.registerLazySingleton<NotificationRemoteDataSource>(
    () => NotificationRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetNotificationsUseCase(sl()));
  sl.registerLazySingleton(() => GetNotificationByIdUseCase(sl()));
  sl.registerLazySingleton(() => MarkNotificationReadUseCase(sl()));
  sl.registerLazySingleton(() => MarkAllNotificationsReadUseCase(sl()));
  sl.registerFactory(
    () => NotificationBloc(
      getNotificationsUseCase: sl(),
      getNotificationByIdUseCase: sl(),
      markNotificationReadUseCase: sl(),
      markAllNotificationsReadUseCase: sl(),
    ),
  );

  // ------------------ Customer Dashboard Slice ------------------
  sl.registerLazySingleton<CustomerDashboardRemoteDataSource>(
    () => CustomerDashboardRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<CustomerDashboardRepository>(
    () => CustomerDashboardRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetCustomerDashboardUseCase(sl()));
  sl.registerFactory(
    () => CustomerDashboardBloc(getCustomerDashboardUseCase: sl()),
  );

  // ------------------ Customer Sites Slice ------------------
  sl.registerLazySingleton<CustomerSitesRemoteDataSource>(
    () => CustomerSitesRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<CustomerSitesRepository>(
    () => CustomerSitesRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetMySitesUseCase(sl()));
  sl.registerLazySingleton(() => GetMySiteByIdUseCase(sl()));
  sl.registerFactory(
    () => CustomerSitesBloc(
      getMySitesUseCase: sl(),
      getMySiteByIdUseCase: sl(),
    ),
  );

  // ------------------ Officer Dashboard Slice ------------------
  sl.registerLazySingleton<OfficerDashboardRemoteDataSource>(
    () => OfficerDashboardRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<OfficerDashboardRepository>(
    () => OfficerDashboardRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetOfficerDashboardUseCase(sl()));
  sl.registerFactory(
    () => OfficerDashboardBloc(getOfficerDashboardUseCase: sl()),
  );

  // ------------------ Equipment Audit Templates Slice ------------------
  sl.registerLazySingleton<EquipmentTemplateRemoteDataSource>(
    () => EquipmentTemplateRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<EquipmentTemplateLocalDataSource>(
    () => EquipmentTemplateLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<EquipmentTemplateRepository>(
    () => EquipmentTemplateRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetEquipmentTemplatesUseCase(sl()));

  // ------------------ Officer Assigned Inspections Slice ------------------
  sl.registerLazySingleton<AssignedInspectionsRemoteDataSource>(
    () => AssignedInspectionsRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<AssignedInspectionsRepository>(
    () => AssignedInspectionsRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetAssignedInspectionsUseCase(sl()));
  sl.registerLazySingleton(() => GetAssignedSiteDetailsUseCase(sl()));
  sl.registerLazySingleton(() => CompleteInspectionUseCase(sl()));
  sl.registerLazySingleton(() => GetOfficerHistoryUseCase(sl()));
  sl.registerFactory(
    () => AssignedInspectionsBloc(
      getAssignedInspectionsUseCase: sl(),
      getAssignedSiteDetailsUseCase: sl(),
      completeInspectionUseCase: sl(),
      getOfficerHistoryUseCase: sl(),
    ),
  );
}
