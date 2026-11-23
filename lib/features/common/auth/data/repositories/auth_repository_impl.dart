import 'package:astha_engineering/core/errors/failures.dart';
import 'package:astha_engineering/core/services/local_storage_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final LocalStorageService localStorageService;

  UserEntity? _cachedUser;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localStorageService,
  });

  @override
  Future<({UserEntity? user, Failure? failure})> login({
    required String email,
    required String password,
    required String roleCode,
  }) async {
    try {
      final user = await remoteDataSource.login(
        email: email,
        password: password,
        roleCode: roleCode,
      );
      _cachedUser = user;
      await localStorageService.saveAuthToken('dummy_token_${user.id}');
      await localStorageService.saveUserRole(user.roleCode);
      return (user: user, failure: null);
    } catch (e) {
      return (user: null, failure: AuthFailure(e.toString()));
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
  }) async {
    try {
      final user = await remoteDataSource.registerAdmin(
        name: name,
        email: email,
        password: password,
        phone: phone,
        companyName: companyName,
        employeeCode: employeeCode,
      );
      _cachedUser = user;
      await localStorageService.saveAuthToken('dummy_token_${user.id}');
      await localStorageService.saveUserRole(user.roleCode);
      return (user: user, failure: null);
    } catch (e) {
      return (user: null, failure: AuthFailure(e.toString()));
    }
  }

  @override
  Future<({bool success, Failure? failure})> forgotPassword({required String email}) async {
    try {
      final res = await remoteDataSource.forgotPassword(email: email);
      return (success: res, failure: null);
    } catch (e) {
      return (success: false, failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<({bool success, Failure? failure})> verifyOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final res = await remoteDataSource.verifyOtp(email: email, otp: otp);
      return (success: res, failure: null);
    } catch (e) {
      return (success: false, failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<({bool success, Failure? failure})> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    try {
      final res = await remoteDataSource.resetPassword(email: email, newPassword: newPassword);
      return (success: res, failure: null);
    } catch (e) {
      return (success: false, failure: ServerFailure(e.toString()));
    }
  }

  @override
  Future<({bool success, Failure? failure})> logout() async {
    _cachedUser = null;
    await localStorageService.clearAll();
    return (success: true, failure: null);
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    return _cachedUser;
  }
}
