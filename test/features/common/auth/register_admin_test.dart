import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astha_engineering/core/errors/exceptions.dart';
import 'package:astha_engineering/core/services/local_storage_service.dart';
import 'package:astha_engineering/core/services/token_manager.dart';
import 'package:astha_engineering/core/utils/input_validators.dart';
import 'package:astha_engineering/core/widgets/country_code_phone_field.dart';
import 'package:astha_engineering/features/common/auth/data/datasources/auth_remote_datasource.dart';
import 'package:astha_engineering/features/common/auth/data/models/auth_response_model.dart';
import 'package:astha_engineering/features/common/auth/data/models/user_model.dart';
import 'package:astha_engineering/features/common/auth/data/repositories/auth_repository_impl.dart';
import 'package:astha_engineering/features/common/auth/domain/usecases/auth_usecases.dart';
import 'package:astha_engineering/features/common/auth/presentation/bloc/auth_bloc.dart';
import 'package:astha_engineering/features/common/auth/presentation/screens/login_screen.dart';
import 'package:astha_engineering/features/common/auth/presentation/screens/otp_verification_screen.dart';
import 'package:astha_engineering/features/common/auth/presentation/widgets/user_avatar_badge.dart';
import 'package:astha_engineering/shared/models/user_role.dart';

class _FakeAuthRemoteDataSource implements AuthRemoteDataSource {
  bool shouldFail = false;
  bool logoutCalled = false;

  @override
  Future<AuthResponseModel> login({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    if (shouldFail) {
      throw const ServerException(message: 'Invalid login credentials.', statusCode: 401);
    }
    return AuthResponseModel(
      success: true,
      message: 'Login successful.',
      user: UserModel.fromJson({
        'id': 2,
        'name': 'Asta Admin',
        'enterprise_name': 'Astha Engineering Solutions Pvt. Ltd.',
        'employee_license_code': 'AE-ADM-024',
        'email': email,
        'phone': '+919876543211',
        'role': role.code,
      }),
      role: role,
      token: 'live_bearer_token_123',
      expiresInDays: 30,
    );
  }

  @override
  Future<AuthResponseModel> registerAdmin({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String companyName,
    required String employeeCode,
    bool termsAccepted = true,
  }) async {
    return AuthResponseModel(
      success: true,
      message: 'Admin account created successfully.',
      user: UserModel.fromJson({
        'id': 3,
        'name': name,
        'enterprise_name': companyName,
        'employee_license_code': employeeCode,
        'email': email,
        'phone': phone,
        'role': 'admin',
      }),
      role: UserRole.admin,
      token: 'signup_bearer_token_456',
    );
  }

  @override
  Future<({bool success, int resendAfterSeconds, String? debugOtp})> forgotPassword({
    required String email,
  }) async {
    return (success: true, resendAfterSeconds: 60, debugOtp: '8724');
  }

  @override
  Future<String> verifyOtp({required String email, required String otp}) async {
    return 'reset_token_abc123';
  }

  @override
  Future<({bool success, int resendAfterSeconds, String? debugOtp})> resendPasswordOtp({
    required String email,
  }) async {
    return (success: true, resendAfterSeconds: 60, debugOtp: '3651');
  }

  @override
  Future<bool> resetPassword({
    required String email,
    required String resetToken,
    required String newPassword,
  }) async {
    return resetToken == 'reset_token_abc123';
  }

  @override
  Future<({bool success, int resendAfterSeconds, String? debugOtp})> sendEmailLoginOtp({
    required String email,
  }) async {
    return (success: true, resendAfterSeconds: 60, debugOtp: '3352');
  }

  @override
  Future<AuthResponseModel> verifyEmailLoginOtp({
    required String email,
    required String otp,
  }) async {
    return AuthResponseModel(
      success: true,
      message: 'Email verified. Login successful.',
      user: UserModel.fromJson({
        'id': 4,
        'name': 'OTP Admin',
        'email': email,
        'role': 'admin',
      }),
      role: UserRole.admin,
      token: 'email_otp_token_789',
    );
  }

  @override
  Future<({bool success, int resendAfterSeconds, String? debugOtp})> resendEmailLoginOtp({
    required String email,
  }) async {
    return (success: true, resendAfterSeconds: 60, debugOtp: '4499');
  }

  @override
  Future<UserModel> getProfile() async {
    return UserModel.fromJson({
      'id': 5,
      'name': 'Firoz Mohammad',
      'enterprise_name': 'DIGIEMPEROR',
      'employee_license_code': 'EMP1',
      'email': 'firoz.digi@gmail.com',
      'phone': '7458086472',
      'profile_image_path': null,
      'language': 'en-US',
      'push_notifications': true,
      'biometric_lock': false,
      'dark_mode': false,
      'email_verified_at': null,
      'created_at': '2026-11-27T08:41:13.000000Z',
      'updated_at': '2026-11-27T12:07:27.000000Z',
      'role': 'admin',
    });
  }

  @override
  Future<UserModel> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    return UserModel.fromJson({
      'id': 5,
      'name': name,
      'enterprise_name': 'DIGIEMPEROR',
      'employee_license_code': 'EMP1',
      'email': email,
      'phone': phone,
      'language': 'en-US',
      'push_notifications': true,
      'biometric_lock': false,
      'dark_mode': false,
      'role': 'admin',
    });
  }

  @override
  Future<({bool pushNotifications, bool biometricLock, bool darkMode})> updatePreferences({
    required bool pushNotifications,
    required bool biometricLock,
    required bool darkMode,
  }) async {
    return (
      pushNotifications: pushNotifications,
      biometricLock: biometricLock,
      darkMode: darkMode,
    );
  }

  @override
  Future<String> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    return 'Password updated successfully. Other login sessions have been revoked.';
  }

  @override
  Future<bool> logout() async {
    logoutCalled = true;
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Auth Feature Clean Architecture & API Integration', () {
    late _FakeAuthRemoteDataSource dataSource;
    late LocalStorageService localStorageService;
    late AuthRepositoryImpl repository;
    late RegisterAdminUseCase registerUseCase;
    late LoginUseCase loginUseCase;
    late ForgotPasswordUseCase forgotUseCase;
    late VerifyOtpUseCase verifyOtpUseCase;
    late ResendPasswordOtpUseCase resendPasswordOtpUseCase;
    late ResetPasswordUseCase resetUseCase;
    late SendEmailLoginOtpUseCase sendEmailLoginOtpUseCase;
    late VerifyEmailLoginOtpUseCase verifyEmailLoginOtpUseCase;
    late ResendEmailLoginOtpUseCase resendEmailLoginOtpUseCase;
    late LogoutUseCase logoutUseCase;
    late GetCurrentUserUseCase getCurrentUserUseCase;
    late FetchProfileUseCase fetchProfileUseCase;
    late UpdateProfileUseCase updateProfileUseCase;
    late UpdatePreferencesUseCase updatePreferencesUseCase;
    late UpdatePasswordUseCase updatePasswordUseCase;

    setUp(() async {
      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      localStorageService = LocalStorageService(sharedPreferences: prefs);
      dataSource = _FakeAuthRemoteDataSource();
      repository = AuthRepositoryImpl(
        remoteDataSource: dataSource,
        localStorageService: localStorageService,
      );
      registerUseCase = RegisterAdminUseCase(repository);
      loginUseCase = LoginUseCase(repository);
      forgotUseCase = ForgotPasswordUseCase(repository);
      verifyOtpUseCase = VerifyOtpUseCase(repository);
      resendPasswordOtpUseCase = ResendPasswordOtpUseCase(repository);
      resetUseCase = ResetPasswordUseCase(repository);
      sendEmailLoginOtpUseCase = SendEmailLoginOtpUseCase(repository);
      verifyEmailLoginOtpUseCase = VerifyEmailLoginOtpUseCase(repository);
      resendEmailLoginOtpUseCase = ResendEmailLoginOtpUseCase(repository);
      logoutUseCase = LogoutUseCase(repository);
      getCurrentUserUseCase = GetCurrentUserUseCase(repository);
      fetchProfileUseCase = FetchProfileUseCase(repository);
      updateProfileUseCase = UpdateProfileUseCase(repository);
      updatePreferencesUseCase = UpdatePreferencesUseCase(repository);
      updatePasswordUseCase = UpdatePasswordUseCase(repository);
    });

    test('UserModel.fromJson safely parses backend integer id and enterprise fields', () {
      final user = UserModel.fromJson({
        'id': 2,
        'name': 'Asta Admin',
        'enterprise_name': 'Astha Engineering Solutions Pvt. Ltd.',
        'employee_license_code': 'AE-ADM-024',
        'email': 'admin@astaengineering1.com',
        'phone': '+919876543211',
        'language': 'en-US',
        'push_notifications': true,
        'biometric_lock': false,
        'role': 'admin',
      });

      expect(user.id, '2');
      expect(user.companyName, 'Astha Engineering Solutions Pvt. Ltd.');
      expect(user.employeeCode, 'AE-ADM-024');
      expect(user.role, UserRole.admin);
      expect(user.pushNotifications, true);
      expect(user.biometricLock, false);
    });

    test('should register admin and persist bearer token securely + user profile', () async {
      final result = await registerUseCase(
        name: 'Vikramaditya Deshmukh',
        email: 'vikram.admin@asthaengineering.in',
        password: 'AdminPassword123!',
        phone: '+919820012345',
        companyName: 'Astha Engineering Solutions Pvt Ltd',
        employeeCode: 'AE-ADM-024',
      );

      expect(result.failure, isNull);
      expect(result.user, isNotNull);
      expect(result.user!.id, '3');
      expect(result.user!.role, UserRole.admin);
      expect(await TokenManager.getToken(), 'signup_bearer_token_456');
      expect(localStorageService.getUserRole(), 'admin');
      expect(localStorageService.getUserProfile()?['email'], 'vikram.admin@asthaengineering.in');
    });

    test('should clear secure token and local storage on logout', () async {
      await loginUseCase(
        email: 'admin@astaengineering1.com',
        password: 'Password123',
        role: UserRole.admin,
      );
      expect(UserRole.admin.accountType, 'admin');
      expect(UserRole.inspectionOfficer.accountType, 'officer');
      expect(UserRole.customer.accountType, 'customer');
      expect(UserRole.fromCode('officer'), UserRole.inspectionOfficer);
      expect(UserRole.fromCode('customer'), UserRole.customer);
      expect(await TokenManager.getToken(), 'live_bearer_token_123');

      final res = await logoutUseCase();
      expect(res.success, true);
      expect(await TokenManager.getToken(), '');
      expect(localStorageService.getUserProfile(), isNull);
    });

    test('AuthBloc emits AuthAuthenticatedState after admin registration', () async {
      final authBloc = AuthBloc(
        loginUseCase: loginUseCase,
        registerAdminUseCase: registerUseCase,
        forgotPasswordUseCase: forgotUseCase,
        verifyOtpUseCase: verifyOtpUseCase,
        resendPasswordOtpUseCase: resendPasswordOtpUseCase,
        resetPasswordUseCase: resetUseCase,
        sendEmailLoginOtpUseCase: sendEmailLoginOtpUseCase,
        verifyEmailLoginOtpUseCase: verifyEmailLoginOtpUseCase,
        resendEmailLoginOtpUseCase: resendEmailLoginOtpUseCase,
        logoutUseCase: logoutUseCase,
        getCurrentUserUseCase: getCurrentUserUseCase,
      );

      expectLater(
        authBloc.stream,
        emitsInOrder([
          isA<AuthLoadingState>(),
          isA<AuthAuthenticatedState>().having(
            (s) => s.user.email,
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
          phone: '+919820012345',
          companyName: 'Astha Engineering Solutions Pvt Ltd',
          employeeCode: 'AE-ADM-024',
        ),
      );
    });

    test('AuthBloc forgot-password OTP flow passes resetToken through verifyOtp', () async {
      final authBloc = AuthBloc(
        loginUseCase: loginUseCase,
        registerAdminUseCase: registerUseCase,
        forgotPasswordUseCase: forgotUseCase,
        verifyOtpUseCase: verifyOtpUseCase,
        resendPasswordOtpUseCase: resendPasswordOtpUseCase,
        resetPasswordUseCase: resetUseCase,
        sendEmailLoginOtpUseCase: sendEmailLoginOtpUseCase,
        verifyEmailLoginOtpUseCase: verifyEmailLoginOtpUseCase,
        resendEmailLoginOtpUseCase: resendEmailLoginOtpUseCase,
        logoutUseCase: logoutUseCase,
        getCurrentUserUseCase: getCurrentUserUseCase,
      );

      expectLater(
        authBloc.stream,
        emitsInOrder([
          isA<AuthLoadingState>(),
          isA<AuthOtpVerifiedState>().having((s) => s.resetToken, 'resetToken', 'reset_token_abc123'),
        ]),
      );

      authBloc.add(const OtpSubmittedEvent(email: 'admin@astaengineering1.com', otp: '1234'));
    });

    test('CountryCodePhoneField respects showCountryCode flag and formats without space', () {
      expect(CountryCodePhoneField.formatWithCode('+91', '7458086472', useCountryCode: true), '+917458086472');
      expect(CountryCodePhoneField.formatWithCode('+91 ', ' 74580 86472 ', useCountryCode: true), '+917458086472');
      expect(CountryCodePhoneField.formatWithCode('+91', '7458086472', useCountryCode: false), '7458086472');
      expect(InputValidators.validatePassword('1234567'), 'Password must be at least 8 characters');
      expect(InputValidators.validatePassword('12345678'), isNull);
    });

    testWidgets('CountryCodePhoneField hides country picker UI when showCountryCode is false', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CountryCodePhoneField(
              label: 'Contact Number',
              showCountryCode: false,
            ),
          ),
        ),
      );
      expect(find.byType(CountryCodePicker), findsNothing);
      expect(find.byType(TextFormField), findsOneWidget);
      expect(find.byIcon(Icons.phone_outlined), findsOneWidget);
    });

    test('AuthResponseModel parses /auth/login, /email-login/verify-otp, and /admin/auth/signup JSON identically', () {
      final parsed = AuthResponseModel.fromJson({
        'success': true,
        'message': 'Email verified. Login successful.',
        'data': {
          'user': {
            'id': 5,
            'name': 'Firoz Mohammad',
            'enterprise_name': 'DIGIEMPEROR',
            'employee_license_code': 'EMP1',
            'email': 'firoz.digi@gmail.com',
            'phone': '7458086472',
            'profile_image_path': null,
            'language': 'en-US',
            'push_notifications': true,
            'biometric_lock': false,
            'email_verified_at': null,
            'created_at': '2026-11-27T08:41:13.000000Z',
            'updated_at': '2026-11-27T08:41:13.000000Z',
            'role': 'admin',
          },
          'role': 'admin',
          'token': 'ae83103f2c7a40ab99a5de50e50beef8614217a2bf86b70925db28e8f8ced62140947a153156ebb1',
          'token_type': 'Bearer',
        },
      });

      expect(parsed.success, true);
      expect(parsed.role, UserRole.admin);
      expect(parsed.tokenType, 'Bearer');
      expect(parsed.token, isNotEmpty);
      expect(parsed.user.id, '5');
      expect(parsed.user.name, 'Firoz Mohammad');
      expect(parsed.user.companyName, 'DIGIEMPEROR');
      expect(parsed.user.employeeCode, 'EMP1');
      expect(parsed.user.phone, '7458086472');
      expect(parsed.user.language, 'en-US');
      expect(parsed.user.createdAt, '2026-11-27T08:41:13.000000Z');
      expect(parsed.user.updatedAt, '2026-11-27T08:41:13.000000Z');
    });

    test('persists user session for restart and wipes all local data on token expiry', () async {
      await loginUseCase(
        email: 'firoz.digi@gmail.com',
        password: 'Password123',
        role: UserRole.admin,
      );

      // Fresh repository instance simulating cold app restart
      final restartedRepo = AuthRepositoryImpl(
        remoteDataSource: dataSource,
        localStorageService: localStorageService,
      );
      final restored = await restartedRepo.getCurrentUser();
      expect(restored, isNotNull);
      expect(restored!.email, 'firoz.digi@gmail.com');
      expect(await TokenManager.getToken(), 'live_bearer_token_123');

      // Simulate expired token
      await localStorageService.saveTokenExpiresAt(
        DateTime.now().toUtc().subtract(const Duration(minutes: 5)),
      );
      final afterExpiry = await restartedRepo.getCurrentUser();
      expect(afterExpiry, isNull);
      expect(await TokenManager.getToken(), '');
      expect(localStorageService.getUserProfile(), isNull);
    });

    test('AuthBloc LogoutEvent calls remote logout API, clears local storage, and emits unauthenticated', () async {
      await loginUseCase(
        email: 'firoz.digi@gmail.com',
        password: 'Password123',
        role: UserRole.admin,
      );

      final authBloc = AuthBloc(
        loginUseCase: loginUseCase,
        registerAdminUseCase: registerUseCase,
        forgotPasswordUseCase: forgotUseCase,
        verifyOtpUseCase: verifyOtpUseCase,
        resendPasswordOtpUseCase: resendPasswordOtpUseCase,
        resetPasswordUseCase: resetUseCase,
        sendEmailLoginOtpUseCase: sendEmailLoginOtpUseCase,
        verifyEmailLoginOtpUseCase: verifyEmailLoginOtpUseCase,
        resendEmailLoginOtpUseCase: resendEmailLoginOtpUseCase,
        logoutUseCase: logoutUseCase,
        getCurrentUserUseCase: getCurrentUserUseCase,
      );

      final statesFuture = expectLater(
        authBloc.stream,
        emitsInOrder([
          isA<AuthLoadingState>(),
          isA<AuthUnauthenticatedState>(),
        ]),
      );

      authBloc.add(LogoutEvent());
      await statesFuture;

      expect(dataSource.logoutCalled, true);
      expect(await TokenManager.getToken(), '');
      expect(localStorageService.getUserProfile(), isNull);
    });

    testWidgets('OtpVerificationScreen displays debug OTP banner at top in debug mode', (tester) async {
      final authBloc = AuthBloc(
        loginUseCase: loginUseCase,
        registerAdminUseCase: registerUseCase,
        forgotPasswordUseCase: forgotUseCase,
        verifyOtpUseCase: verifyOtpUseCase,
        resendPasswordOtpUseCase: resendPasswordOtpUseCase,
        resetPasswordUseCase: resetUseCase,
        sendEmailLoginOtpUseCase: sendEmailLoginOtpUseCase,
        verifyEmailLoginOtpUseCase: verifyEmailLoginOtpUseCase,
        resendEmailLoginOtpUseCase: resendEmailLoginOtpUseCase,
        logoutUseCase: logoutUseCase,
        getCurrentUserUseCase: getCurrentUserUseCase,
      );

      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: const MaterialApp(
            home: OtpVerificationScreen(
              email: 'firoz.digi@gmail.com',
              isEmailLogin: true,
              initialDebugOtp: '8724',
            ),
          ),
        ),
      );

      expect(find.text('Debug OTP: 8724'), findsOneWidget);
      expect(find.text('Fill OTP'), findsOneWidget);
    });

    testWidgets('LoginScreen pre-fills remembered credentials when checked and stays empty when unchecked', (tester) async {
      await loginUseCase(
        email: 'firoz.digi@gmail.com',
        password: 'Password123',
        role: UserRole.admin,
        rememberMe: true,
      );
      await logoutUseCase();

      final authBloc = AuthBloc(
        loginUseCase: loginUseCase,
        registerAdminUseCase: registerUseCase,
        forgotPasswordUseCase: forgotUseCase,
        verifyOtpUseCase: verifyOtpUseCase,
        resendPasswordOtpUseCase: resendPasswordOtpUseCase,
        resetPasswordUseCase: resetUseCase,
        sendEmailLoginOtpUseCase: sendEmailLoginOtpUseCase,
        verifyEmailLoginOtpUseCase: verifyEmailLoginOtpUseCase,
        resendEmailLoginOtpUseCase: resendEmailLoginOtpUseCase,
        logoutUseCase: logoutUseCase,
        getCurrentUserUseCase: getCurrentUserUseCase,
      );

      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: const MaterialApp(home: LoginScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('firoz.digi@gmail.com'), findsOneWidget);
      expect(find.text('Password123'), findsOneWidget);

      await loginUseCase(
        email: 'firoz.digi@gmail.com',
        password: 'Password123',
        role: UserRole.admin,
        rememberMe: false,
      );
      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: const MaterialApp(key: ValueKey('fresh_login'), home: LoginScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('firoz.digi@gmail.com'), findsNothing);
      expect(find.text('Password123'), findsNothing);
    });

    test('FetchProfileUseCase fetches /me profile and updates cached local storage', () async {
      final res = await fetchProfileUseCase();
      expect(res.failure, isNull);
      expect(res.user, isNotNull);
      expect(res.user!.name, 'Firoz Mohammad');
      expect(res.user!.companyName, 'DIGIEMPEROR');
      expect(res.user!.employeeCode, 'EMP1');
      expect(res.user!.darkMode, false);
      expect(localStorageService.getUserProfile()?['name'], 'Firoz Mohammad');
      expect(localStorageService.getUserProfile()?['dark_mode'], false);
    });

    test('Profile update, preferences, and password APIs persist updated user & credentials', () async {
      await loginUseCase(
        email: 'firoz.digi@gmail.com',
        password: 'Password123',
        role: UserRole.admin,
        rememberMe: true,
      );

      final profRes = await updateProfileUseCase(
        name: 'Firoz M.',
        email: 'firoz.new@gmail.com',
        phone: '9988776655',
      );
      expect(profRes.failure, isNull);
      expect(profRes.user!.name, 'Firoz M.');
      expect(localStorageService.getUserProfile()?['name'], 'Firoz M.');

      final prefRes = await updatePreferencesUseCase(
        pushNotifications: false,
        biometricLock: true,
        darkMode: true,
      );
      expect(prefRes.failure, isNull);
      expect(prefRes.user!.pushNotifications, false);
      expect(prefRes.user!.biometricLock, true);
      expect(prefRes.user!.darkMode, true);
      expect(localStorageService.getUserProfile()?['dark_mode'], true);

      final pwRes = await updatePasswordUseCase(
        currentPassword: 'Password123',
        newPassword: 'NewPassword123',
      );
      expect(pwRes.failure, isNull);
      expect(pwRes.message, contains('Password updated successfully'));
      final creds = await TokenManager.getRememberedCredentials();
      expect(creds?.email, 'firoz.new@gmail.com');
      expect(creds?.password, 'NewPassword123');
    });

    testWidgets('UserAvatarBadge displays logged-in user initials dynamically', (tester) async {
      final authBloc = AuthBloc(
        loginUseCase: loginUseCase,
        registerAdminUseCase: registerUseCase,
        forgotPasswordUseCase: forgotUseCase,
        verifyOtpUseCase: verifyOtpUseCase,
        resendPasswordOtpUseCase: resendPasswordOtpUseCase,
        resetPasswordUseCase: resetUseCase,
        sendEmailLoginOtpUseCase: sendEmailLoginOtpUseCase,
        verifyEmailLoginOtpUseCase: verifyEmailLoginOtpUseCase,
        resendEmailLoginOtpUseCase: resendEmailLoginOtpUseCase,
        logoutUseCase: logoutUseCase,
        getCurrentUserUseCase: getCurrentUserUseCase,
        fetchProfileUseCase: fetchProfileUseCase,
        updateProfileUseCase: updateProfileUseCase,
        updatePreferencesUseCase: updatePreferencesUseCase,
        updatePasswordUseCase: updatePasswordUseCase,
      );

      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: const MaterialApp(
            home: Scaffold(body: UserAvatarBadge()),
          ),
        ),
      );
      authBloc.add(
        const LoginSubmittedEvent(
          email: 'firoz.digi@gmail.com',
          password: 'Password123',
          role: UserRole.admin,
        ),
      );
      await tester.pumpAndSettle();

      // Fake login returns "Asta Admin" -> "AA", and initialsFor("Firoz Mohammad") -> "FM"
      expect(find.text('AA'), findsOneWidget);
      expect(UserAvatarBadge.initialsFor('Firoz Mohammad'), 'FM');
    });

    test('Officer login payload with full_name, mobile_number, and employee_id parses accurately', () {
      final officerJson = {
        'id': 6,
        'admin_id': 5,
        'full_name': 'Rohan',
        'email': 'firoz.digi2@gmail.com',
        'mobile_number': '7458086473',
        'employee_id': 'EMP2',
        'certification': 'ISO',
        'role': 'inspector',
        'profile_image_path': 'staff-profile-images/sample.jpg',
        'profile_image_url': 'https://terrific-lemonchiffon-dragonfly-40.hostingersite.com/storage/staff-profile-images/sample.jpg',
        'is_active': true,
      };

      final user = UserModel.fromJson(officerJson);
      expect(user.id, '6');
      expect(user.name, 'Rohan');
      expect(user.phone, '7458086473');
      expect(user.employeeCode, 'EMP2');
      expect(user.role, UserRole.inspectionOfficer);
      expect(user.avatarUrl, 'https://terrific-lemonchiffon-dragonfly-40.hostingersite.com/storage/staff-profile-images/sample.jpg');
    });
  });
}
