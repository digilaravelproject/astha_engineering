import 'package:astha_engineering/core/errors/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<({UserEntity? user, Failure? failure})> login({
    required String email,
    required String password,
    required String roleCode,
  });

  Future<({UserEntity? user, Failure? failure})> registerAdmin({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String companyName,
    required String employeeCode,
  });

  Future<({bool success, Failure? failure})> forgotPassword({required String email});

  Future<({bool success, Failure? failure})> verifyOtp({
    required String email,
    required String otp,
  });

  Future<({bool success, Failure? failure})> resetPassword({
    required String email,
    required String newPassword,
  });

  Future<({bool success, Failure? failure})> logout();

  Future<UserEntity?> getCurrentUser();
}
