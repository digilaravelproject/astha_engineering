import 'package:astha_engineering/core/errors/exceptions.dart';
import 'package:astha_engineering/core/errors/failures.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/core/services/local_storage_service.dart';
import 'package:astha_engineering/core/services/token_manager.dart';
import 'package:astha_engineering/shared/models/user_role.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final LocalStorageService localStorageService;
  final ApiClient? apiClient;

  UserEntity? _cachedUser;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localStorageService,
    this.apiClient,
  });

  Future<void> _persistSession(
    AuthResponseModel auth, {
    bool rememberMe = true,
  }) async {
    _cachedUser = auth.user;
    await TokenManager.saveToken(auth.token);
    await localStorageService.saveUserRole(auth.role.code);
    await localStorageService.saveUserId(auth.user.id);
    await localStorageService.saveUserProfile(auth.user.toJson());
    await localStorageService.saveRememberMe(rememberMe);
    final expiresAt = auth.expiresInDays != null
        ? DateTime.now().toUtc().add(Duration(days: auth.expiresInDays!))
        : null;
    await localStorageService.saveTokenExpiresAt(expiresAt);
  }

  Failure _mapFailure(Object error, {bool isAuth = false}) {
    if (error is ServerException) {
      return isAuth ? AuthFailure(error.message) : ServerFailure(error.message);
    }
    if (error is NetworkException) {
      return NetworkFailure(error.message);
    }
    final text = error.toString();
    return isAuth ? AuthFailure(text) : ServerFailure(text);
  }

  @override
  Future<({UserEntity? user, Failure? failure})> login({
    required String email,
    required String password,
    required UserRole role,
    bool rememberMe = true,
  }) async {
    try {
      final result = await remoteDataSource.login(
        email: email,
        password: password,
        role: role,
      );
      await _persistSession(result, rememberMe: rememberMe);
      if (rememberMe) {
        await TokenManager.saveRememberedCredentials(
          email: email,
          password: password,
          roleCode: role.code,
        );
      } else {
        await TokenManager.clearRememberedCredentials();
      }
      return (user: result.user, failure: null);
    } catch (e) {
      return (user: null, failure: _mapFailure(e, isAuth: true));
    }
  }

  @override
  Future<({UserEntity? user, Failure? failure})> registerAdmin({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String companyName,
    required String employeeCode,
    bool termsAccepted = true,
  }) async {
    try {
      final result = await remoteDataSource.registerAdmin(
        name: name,
        email: email,
        password: password,
        phone: phone,
        companyName: companyName,
        employeeCode: employeeCode,
        termsAccepted: termsAccepted,
      );
      await _persistSession(result, rememberMe: true);
      return (user: result.user, failure: null);
    } catch (e) {
      return (user: null, failure: _mapFailure(e, isAuth: true));
    }
  }

  @override
  Future<({bool success, int resendAfterSeconds, String? debugOtp, Failure? failure})> forgotPassword({
    required String email,
  }) async {
    try {
      final res = await remoteDataSource.forgotPassword(email: email);
      return (
        success: res.success,
        resendAfterSeconds: res.resendAfterSeconds,
        debugOtp: res.debugOtp,
        failure: null,
      );
    } catch (e) {
      return (success: false, resendAfterSeconds: 60, debugOtp: null, failure: _mapFailure(e));
    }
  }

  @override
  Future<({String? resetToken, Failure? failure})> verifyOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final resetToken = await remoteDataSource.verifyOtp(email: email, otp: otp);
      return (resetToken: resetToken, failure: null);
    } catch (e) {
      return (resetToken: null, failure: _mapFailure(e));
    }
  }

  @override
  Future<({bool success, int resendAfterSeconds, String? debugOtp, Failure? failure})> resendPasswordOtp({
    required String email,
  }) async {
    try {
      final res = await remoteDataSource.resendPasswordOtp(email: email);
      return (
        success: res.success,
        resendAfterSeconds: res.resendAfterSeconds,
        debugOtp: res.debugOtp,
        failure: null,
      );
    } catch (e) {
      return (success: false, resendAfterSeconds: 60, debugOtp: null, failure: _mapFailure(e));
    }
  }

  @override
  Future<({bool success, Failure? failure})> resetPassword({
    required String email,
    required String resetToken,
    required String newPassword,
  }) async {
    try {
      final res = await remoteDataSource.resetPassword(
        email: email,
        resetToken: resetToken,
        newPassword: newPassword,
      );
      return (success: res, failure: null);
    } catch (e) {
      return (success: false, failure: _mapFailure(e));
    }
  }

  @override
  Future<({bool success, int resendAfterSeconds, String? debugOtp, Failure? failure})> sendEmailLoginOtp({
    required String email,
  }) async {
    try {
      final res = await remoteDataSource.sendEmailLoginOtp(email: email);
      return (
        success: res.success,
        resendAfterSeconds: res.resendAfterSeconds,
        debugOtp: res.debugOtp,
        failure: null,
      );
    } catch (e) {
      return (success: false, resendAfterSeconds: 60, debugOtp: null, failure: _mapFailure(e));
    }
  }

  @override
  Future<({UserEntity? user, Failure? failure})> verifyEmailLoginOtp({
    required String email,
    required String otp,
    bool rememberMe = true,
  }) async {
    try {
      final result = await remoteDataSource.verifyEmailLoginOtp(email: email, otp: otp);
      await _persistSession(result, rememberMe: rememberMe);
      return (user: result.user, failure: null);
    } catch (e) {
      return (user: null, failure: _mapFailure(e, isAuth: true));
    }
  }

  @override
  Future<({bool success, int resendAfterSeconds, String? debugOtp, Failure? failure})> resendEmailLoginOtp({
    required String email,
  }) async {
    try {
      final res = await remoteDataSource.resendEmailLoginOtp(email: email);
      return (
        success: res.success,
        resendAfterSeconds: res.resendAfterSeconds,
        debugOtp: res.debugOtp,
        failure: null,
      );
    } catch (e) {
      return (success: false, resendAfterSeconds: 60, debugOtp: null, failure: _mapFailure(e));
    }
  }

  @override
  Future<({UserEntity? user, Failure? failure})> fetchProfile() async {
    try {
      final user = await remoteDataSource.getProfile();
      _cachedUser = user;
      await localStorageService.saveUserRole(user.roleCode);
      await localStorageService.saveUserId(user.id);
      await localStorageService.saveUserProfile(user.toJson());
      return (user: user, failure: null);
    } catch (e) {
      return (user: null, failure: _mapFailure(e));
    }
  }

  @override
  Future<({UserEntity? user, Failure? failure})> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    try {
      final user = await remoteDataSource.updateProfile(
        name: name,
        email: email,
        phone: phone,
      );
      _cachedUser = user;
      await localStorageService.saveUserRole(user.roleCode);
      await localStorageService.saveUserId(user.id);
      await localStorageService.saveUserProfile(user.toJson());

      final savedCreds = await TokenManager.getRememberedCredentials();
      if (savedCreds != null) {
        await TokenManager.saveRememberedCredentials(
          email: user.email,
          password: savedCreds.password,
          roleCode: savedCreds.roleCode,
        );
      }
      return (user: user, failure: null);
    } catch (e) {
      return (user: null, failure: _mapFailure(e));
    }
  }

  @override
  Future<({UserEntity? user, Failure? failure})> updatePreferences({
    required bool pushNotifications,
    required bool biometricLock,
    required bool darkMode,
  }) async {
    try {
      final prefs = await remoteDataSource.updatePreferences(
        pushNotifications: pushNotifications,
        biometricLock: biometricLock,
        darkMode: darkMode,
      );
      final base = _cachedUser ?? await getCurrentUser();
      if (base != null) {
        final updated = UserModel.fromEntity(
          base.copyWith(
            pushNotifications: prefs.pushNotifications,
            biometricLock: prefs.biometricLock,
            darkMode: prefs.darkMode,
          ),
        );
        _cachedUser = updated;
        await localStorageService.saveUserProfile(updated.toJson());
        return (user: updated, failure: null);
      }
      return await fetchProfile();
    } catch (e) {
      return (user: null, failure: _mapFailure(e));
    }
  }

  @override
  Future<({String? message, Failure? failure})> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final msg = await remoteDataSource.updatePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      final savedCreds = await TokenManager.getRememberedCredentials();
      if (savedCreds != null) {
        await TokenManager.saveRememberedCredentials(
          email: savedCreds.email,
          password: newPassword,
          roleCode: savedCreds.roleCode,
        );
      }
      return (message: msg, failure: null);
    } catch (e) {
      return (message: null, failure: _mapFailure(e));
    }
  }

  @override
  Future<void> clearLocalSession() async {
    _cachedUser = null;
    await TokenManager.clearToken();
    await localStorageService.clearAll();
    await apiClient?.clearCache();
  }

  @override
  Future<({bool success, Failure? failure})> logout() async {
    try {
      final token = await TokenManager.getToken();
      if (token.isNotEmpty) {
        await remoteDataSource.logout();
      }
    } catch (_) {
      // Always wipe local session even if token already expired or server unreachable.
    } finally {
      await clearLocalSession();
    }
    return (success: true, failure: null);
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    if (localStorageService.isTokenExpired()) {
      await clearLocalSession();
      return null;
    }

    if (_cachedUser != null) return _cachedUser;
    if (!localStorageService.getRememberMe()) return null;

    final token = await TokenManager.getToken();
    if (token.isEmpty) return null;

    final profile = localStorageService.getUserProfile();
    if (profile == null) return null;

    _cachedUser = UserModel.fromJson(
      profile,
      fallbackRole: localStorageService.getUserRole(),
    );
    return _cachedUser;
  }
}
