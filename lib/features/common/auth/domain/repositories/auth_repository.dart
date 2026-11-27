import 'package:astha_engineering/core/errors/failures.dart';
import 'package:astha_engineering/shared/models/user_role.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<({UserEntity? user, Failure? failure})> login({
    required String email,
    required String password,
    required UserRole role,
    bool rememberMe = true,
  });

  Future<({UserEntity? user, Failure? failure})> registerAdmin({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String companyName,
    required String employeeCode,
    bool termsAccepted = true,
  });

  Future<({bool success, int resendAfterSeconds, String? debugOtp, Failure? failure})> forgotPassword({
    required String email,
  });

  Future<({String? resetToken, Failure? failure})> verifyOtp({
    required String email,
    required String otp,
  });

  Future<({bool success, int resendAfterSeconds, String? debugOtp, Failure? failure})> resendPasswordOtp({
    required String email,
  });

  Future<({bool success, Failure? failure})> resetPassword({
    required String email,
    required String resetToken,
    required String newPassword,
  });

  Future<({bool success, int resendAfterSeconds, String? debugOtp, Failure? failure})> sendEmailLoginOtp({
    required String email,
  });

  Future<({UserEntity? user, Failure? failure})> verifyEmailLoginOtp({
    required String email,
    required String otp,
    bool rememberMe = true,
  });

  Future<({bool success, int resendAfterSeconds, String? debugOtp, Failure? failure})> resendEmailLoginOtp({
    required String email,
  });

  Future<({bool success, Failure? failure})> logout();

  Future<({UserEntity? user, Failure? failure})> fetchProfile();

  Future<({UserEntity? user, Failure? failure})> updateProfile({
    required String name,
    required String email,
    required String phone,
  });

  Future<({UserEntity? user, Failure? failure})> updatePreferences({
    required bool pushNotifications,
    required bool biometricLock,
    required bool darkMode,
  });

  Future<({String? message, Failure? failure})> updatePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<void> clearLocalSession();

  Future<UserEntity?> getCurrentUser();
}
