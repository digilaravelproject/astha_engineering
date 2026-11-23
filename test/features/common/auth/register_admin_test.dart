import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/core/services/local_storage_service.dart';
import 'package:astha_engineering/features/common/auth/data/datasources/auth_remote_datasource.dart';
import 'package:astha_engineering/features/common/auth/data/repositories/auth_repository_impl.dart';
import 'package:astha_engineering/features/common/auth/domain/usecases/auth_usecases.dart';
import 'package:astha_engineering/features/common/auth/presentation/bloc/auth_bloc.dart';
import 'package:astha_engineering/shared/models/user_role.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('RegisterAdminUseCase and AuthRepositoryImpl', () {
    late AuthRemoteDataSource dataSource;
    late LocalStorageService localStorageService;
    late AuthRepositoryImpl repository;
    late RegisterAdminUseCase useCase;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      localStorageService = LocalStorageService(sharedPreferences: prefs);
      final apiClient = ApiClient(dio: Dio());
      dataSource = AuthRemoteDataSourceImpl(apiClient: apiClient);
      repository = AuthRepositoryImpl(
        remoteDataSource: dataSource,
        localStorageService: localStorageService,
      );
      useCase = RegisterAdminUseCase(repository);
    });

    test('should successfully register a new admin and return user entity', () async {
      final result = await useCase(
        name: 'Vikramaditya Deshmukh',
        email: 'vikram.admin@asthaengineering.in',
        password: 'AdminPassword123!',
        phone: '+91 98200 12345',
        companyName: 'Astha Engineering Solutions Pvt Ltd',
        employeeCode: 'AE-ADM-024',
      );

      expect(result.failure, isNull);
      expect(result.user, isNotNull);
      expect(result.user!.name, 'Vikramaditya Deshmukh');
      expect(result.user!.email, 'vikram.admin@asthaengineering.in');
      expect(result.user!.role, UserRole.admin);
      expect(result.user!.companyName, 'Astha Engineering Solutions Pvt Ltd');
      expect(result.user!.employeeCode, 'AE-ADM-024');
    });

    test('should save auth token and user role in local storage upon successful registration', () async {
      final result = await useCase(
        name: 'Super Admin',
        email: 'superadmin@asthaengineering.in',
        password: 'Password999!',
        phone: '+91 99999 88888',
        companyName: 'Astha Heavy Works',
        employeeCode: 'AE-ADM-099',
      );

      expect(result.failure, isNull);
      expect(localStorageService.getAuthToken(), isNotNull);
      expect(localStorageService.getUserRole(), 'admin');
    });

    test('AuthBloc should emit AuthRegistrationOtpPendingState after admin registration', () async {
      final authBloc = AuthBloc(
        loginUseCase: LoginUseCase(repository),
        registerAdminUseCase: useCase,
        forgotPasswordUseCase: ForgotPasswordUseCase(repository),
        verifyOtpUseCase: VerifyOtpUseCase(repository),
        resetPasswordUseCase: ResetPasswordUseCase(repository),
        logoutUseCase: LogoutUseCase(repository),
      );

      expectLater(
        authBloc.stream,
        emitsInOrder([
          isA<AuthLoadingState>(),
          isA<AuthRegistrationOtpPendingState>().having(
            (s) => s.email,
            'email',
            'vikram.admin@asthaengineering.in',
          ),
        ]),
      );

      authBloc.add(
        const RegisterAdminSubmittedEvent(
          name: 'Vikramaditya Deshmukh',
          email: 'vikram.admin@asthaengineering.in',
          password: 'AdminPassword123!',
          phone: '+91 98200 12345',
          companyName: 'Astha Engineering Solutions Pvt Ltd',
          employeeCode: 'AE-ADM-024',
        ),
      );
    });
  });
}
