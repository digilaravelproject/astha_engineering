import 'package:dio/dio.dart';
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

// Admin Modular Slices
import '../../features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';

import '../../features/admin/customers/data/datasources/customer_remote_datasource.dart';
import '../../features/admin/customers/data/repositories/customer_repository_impl.dart';
import '../../features/admin/customers/domain/repositories/customer_repository.dart';
import '../../features/admin/customers/domain/usecases/customer_usecases.dart';

import '../../features/admin/sites/data/datasources/site_remote_datasource.dart';
import '../../features/admin/sites/data/repositories/site_repository_impl.dart';
import '../../features/admin/sites/domain/repositories/site_repository.dart';
import '../../features/admin/sites/domain/usecases/site_usecases.dart';

import '../../features/admin/equipment/data/datasources/equipment_remote_datasource.dart';
import '../../features/admin/equipment/data/repositories/equipment_repository_impl.dart';
import '../../features/admin/equipment/domain/repositories/equipment_repository.dart';
import '../../features/admin/equipment/domain/usecases/equipment_usecases.dart';

import '../../features/admin/officers/data/datasources/officer_remote_datasource.dart';
import '../../features/admin/officers/data/repositories/officer_repository_impl.dart';
import '../../features/admin/officers/domain/repositories/officer_repository.dart';
import '../../features/admin/officers/domain/usecases/officer_usecases.dart';

import '../../features/admin/inspections/data/datasources/inspection_remote_datasource.dart';
import '../../features/admin/inspections/data/repositories/inspection_repository_impl.dart';
import '../../features/admin/inspections/domain/repositories/inspection_repository.dart';
import '../../features/admin/inspections/domain/usecases/inspection_usecases.dart';

import '../../features/admin/reports/data/datasources/report_remote_datasource.dart';
import '../../features/admin/reports/data/repositories/report_repository_impl.dart';
import '../../features/admin/reports/domain/repositories/report_repository.dart';
import '../../features/admin/reports/domain/usecases/report_usecases.dart';

import '../../features/admin/notifications/data/datasources/notification_remote_datasource.dart';
import '../../features/admin/notifications/data/repositories/notification_repository_impl.dart';
import '../../features/admin/notifications/domain/repositories/notification_repository.dart';
import '../../features/admin/notifications/domain/usecases/notification_usecases.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  sl.registerLazySingleton<Dio>(() => Dio());

  // Core Services & Network
  sl.registerLazySingleton<ApiClient>(() => ApiClient(dio: sl()));
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl());
  sl.registerLazySingleton<LocalStorageService>(() => LocalStorageService(sharedPreferences: sl()));
  sl.registerLazySingleton<NotificationService>(() => NotificationService());
  sl.registerLazySingleton<FileUploadService>(() => FileUploadService());
  sl.registerLazySingleton<PdfService>(() => PdfService());
  sl.registerLazySingleton<LocationService>(() => LocationService());
  sl.registerLazySingleton<AnalyticsService>(() => AnalyticsService());

  // ------------------ Common / Auth Feature ------------------
  sl.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(apiClient: sl()));
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localStorageService: sl(),
    ),
  );
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => RegisterAdminUseCase(sl()));
  sl.registerLazySingleton(() => ForgotPasswordUseCase(sl()));
  sl.registerLazySingleton(() => VerifyOtpUseCase(sl()));
  sl.registerLazySingleton(() => ResetPasswordUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));

  sl.registerFactory(
    () => AuthBloc(
      loginUseCase: sl(),
      registerAdminUseCase: sl(),
      forgotPasswordUseCase: sl(),
      verifyOtpUseCase: sl(),
      resetPasswordUseCase: sl(),
      logoutUseCase: sl(),
    ),
  );

  // ------------------ Admin Dashboard Bloc ------------------
  sl.registerFactory(
    () => AdminBloc(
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
  sl.registerLazySingleton<CustomerRemoteDataSource>(() => CustomerRemoteDataSourceImpl());
  sl.registerLazySingleton<CustomerRepository>(() => CustomerRepositoryImpl(remoteDataSource: sl()));
  sl.registerLazySingleton(() => GetCustomersUseCase(sl()));
  sl.registerLazySingleton(() => AddCustomerUseCase(sl()));

  // ------------------ Admin Sites Slice ------------------
  sl.registerLazySingleton<SiteRemoteDataSource>(() => SiteRemoteDataSourceImpl());
  sl.registerLazySingleton<SiteRepository>(() => SiteRepositoryImpl(remoteDataSource: sl()));
  sl.registerLazySingleton(() => GetSitesUseCase(sl()));
  sl.registerLazySingleton(() => AddSiteUseCase(sl()));

  // ------------------ Admin Equipment Slice ------------------
  sl.registerLazySingleton<EquipmentRemoteDataSource>(() => EquipmentRemoteDataSourceImpl());
  sl.registerLazySingleton<EquipmentRepository>(() => EquipmentRepositoryImpl(remoteDataSource: sl()));
  sl.registerLazySingleton(() => GetEquipmentUseCase(sl()));
  sl.registerLazySingleton(() => AddEquipmentUseCase(sl()));

  // ------------------ Admin Officers Slice ------------------
  sl.registerLazySingleton<OfficerRemoteDataSource>(() => OfficerRemoteDataSourceImpl());
  sl.registerLazySingleton<OfficerRepository>(() => OfficerRepositoryImpl(remoteDataSource: sl()));
  sl.registerLazySingleton(() => GetOfficersUseCase(sl()));
  sl.registerLazySingleton(() => AddOfficerUseCase(sl()));

  // ------------------ Admin Inspections Slice ------------------
  sl.registerLazySingleton<InspectionRemoteDataSource>(() => InspectionRemoteDataSourceImpl());
  sl.registerLazySingleton<InspectionRepository>(() => InspectionRepositoryImpl(remoteDataSource: sl()));
  sl.registerLazySingleton(() => GetInspectionsUseCase(sl()));
  sl.registerLazySingleton(() => AssignInspectionUseCase(sl()));
  sl.registerLazySingleton(() => RescheduleInspectionUseCase(sl()));

  // ------------------ Admin Reports Slice ------------------
  sl.registerLazySingleton<ReportRemoteDataSource>(() => ReportRemoteDataSourceImpl());
  sl.registerLazySingleton<ReportRepository>(() => ReportRepositoryImpl(remoteDataSource: sl()));
  sl.registerLazySingleton(() => GetReportsUseCase(sl()));

  // ------------------ Admin Notifications Slice ------------------
  sl.registerLazySingleton<NotificationRemoteDataSource>(() => NotificationRemoteDataSourceImpl());
  sl.registerLazySingleton<NotificationRepository>(() => NotificationRepositoryImpl(remoteDataSource: sl()));
  sl.registerLazySingleton(() => GetNotificationsUseCase(sl()));
}
