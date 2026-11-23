import 'package:astha_engineering/core/errors/failures.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  Future<({UserEntity? user, Failure? failure})> call({
    required String email,
    required String password,
    required String roleCode,
  }) async {
    return await repository.login(email: email, password: password, roleCode: roleCode);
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
  }) async {
    return await repository.registerAdmin(
      name: name,
      email: email,
      password: password,
      phone: phone,
      companyName: companyName,
      employeeCode: employeeCode,
    );
  }
}

class ForgotPasswordUseCase {
  final AuthRepository repository;

  ForgotPasswordUseCase(this.repository);

  Future<({bool success, Failure? failure})> call({required String email}) async {
    return await repository.forgotPassword(email: email);
  }
}

class VerifyOtpUseCase {
  final AuthRepository repository;

  VerifyOtpUseCase(this.repository);

  Future<({bool success, Failure? failure})> call({required String email, required String otp}) async {
    return await repository.verifyOtp(email: email, otp: otp);
  }
}

class ResetPasswordUseCase {
  final AuthRepository repository;

  ResetPasswordUseCase(this.repository);

  Future<({bool success, Failure? failure})> call({required String email, required String newPassword}) async {
    return await repository.resetPassword(email: email, newPassword: newPassword);
  }
}

class LogoutUseCase {
  final AuthRepository repository;

  LogoutUseCase(this.repository);

  Future<({bool success, Failure? failure})> call() async {
    return await repository.logout();
  }
}
