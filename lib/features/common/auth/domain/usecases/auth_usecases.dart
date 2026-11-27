import 'package:astha_engineering/core/errors/failures.dart';
import 'package:astha_engineering/shared/models/user_role.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  Future<({UserEntity? user, Failure? failure})> call({
    required String email,
    required String password,
    required UserRole role,
    bool rememberMe = true,
  }) async {
    return await repository.login(
      email: email,
      password: password,
      role: role,
      rememberMe: rememberMe,
    );
  }
}

class RegisterAdminUseCase {
  final AuthRepository repository;

  RegisterAdminUseCase(this.repository);

  Future<({UserEntity? user, Failure? failure})> call({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String companyName,
    required String employeeCode,
    bool termsAccepted = true,
  }) async {
    return await repository.registerAdmin(
      name: name,
      email: email,
      password: password,
      phone: phone,
      companyName: companyName,
      employeeCode: employeeCode,
      termsAccepted: termsAccepted,
    );
  }
}

class ForgotPasswordUseCase {
  final AuthRepository repository;

  ForgotPasswordUseCase(this.repository);

  Future<({bool success, int resendAfterSeconds, String? debugOtp, Failure? failure})> call({
    required String email,
  }) async {
    return await repository.forgotPassword(email: email);
  }
}

class VerifyOtpUseCase {
  final AuthRepository repository;

  VerifyOtpUseCase(this.repository);

  Future<({String? resetToken, Failure? failure})> call({
    required String email,
    required String otp,
  }) async {
    return await repository.verifyOtp(email: email, otp: otp);
  }
}

class ResendPasswordOtpUseCase {
  final AuthRepository repository;

  ResendPasswordOtpUseCase(this.repository);

  Future<({bool success, int resendAfterSeconds, String? debugOtp, Failure? failure})> call({
    required String email,
  }) async {
    return await repository.resendPasswordOtp(email: email);
  }
}

class ResetPasswordUseCase {
  final AuthRepository repository;

  ResetPasswordUseCase(this.repository);

  Future<({bool success, Failure? failure})> call({
    required String email,
    required String resetToken,
    required String newPassword,
  }) async {
    return await repository.resetPassword(
      email: email,
      resetToken: resetToken,
      newPassword: newPassword,
    );
  }
}

class SendEmailLoginOtpUseCase {
  final AuthRepository repository;

  SendEmailLoginOtpUseCase(this.repository);

  Future<({bool success, int resendAfterSeconds, String? debugOtp, Failure? failure})> call({
    required String email,
  }) async {
    return await repository.sendEmailLoginOtp(email: email);
  }
}

class VerifyEmailLoginOtpUseCase {
  final AuthRepository repository;

  VerifyEmailLoginOtpUseCase(this.repository);

  Future<({UserEntity? user, Failure? failure})> call({
    required String email,
    required String otp,
    bool rememberMe = true,
  }) async {
    return await repository.verifyEmailLoginOtp(
      email: email,
      otp: otp,
      rememberMe: rememberMe,
    );
  }
}

class ResendEmailLoginOtpUseCase {
  final AuthRepository repository;

  ResendEmailLoginOtpUseCase(this.repository);

  Future<({bool success, int resendAfterSeconds, String? debugOtp, Failure? failure})> call({
    required String email,
  }) async {
    return await repository.resendEmailLoginOtp(email: email);
  }
}

class LogoutUseCase {
  final AuthRepository repository;

  LogoutUseCase(this.repository);

  Future<({bool success, Failure? failure})> call() async {
    return await repository.logout();
  }
}

class GetCurrentUserUseCase {
  final AuthRepository repository;

  GetCurrentUserUseCase(this.repository);

  Future<UserEntity?> call() async {
    return await repository.getCurrentUser();
  }
}

class FetchProfileUseCase {
  final AuthRepository repository;

  FetchProfileUseCase(this.repository);

  Future<({UserEntity? user, Failure? failure})> call() async {
    return await repository.fetchProfile();
  }
}

class UpdateProfileUseCase {
  final AuthRepository repository;

  UpdateProfileUseCase(this.repository);

  Future<({UserEntity? user, Failure? failure})> call({
    required String name,
    required String email,
    required String phone,
  }) async {
    return await repository.updateProfile(
      name: name,
      email: email,
      phone: phone,
    );
  }
}

class UpdatePreferencesUseCase {
  final AuthRepository repository;

  UpdatePreferencesUseCase(this.repository);

  Future<({UserEntity? user, Failure? failure})> call({
    required bool pushNotifications,
    required bool biometricLock,
    required bool darkMode,
  }) async {
    return await repository.updatePreferences(
      pushNotifications: pushNotifications,
      biometricLock: biometricLock,
      darkMode: darkMode,
    );
  }
}

class UpdatePasswordUseCase {
  final AuthRepository repository;

  UpdatePasswordUseCase(this.repository);

  Future<({String? message, Failure? failure})> call({
    required String currentPassword,
    required String newPassword,
  }) async {
    return await repository.updatePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }
}
