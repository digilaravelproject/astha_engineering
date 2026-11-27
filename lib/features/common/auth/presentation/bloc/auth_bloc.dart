import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/shared/models/user_role.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/auth_usecases.dart';

// EVENTS
abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class CheckAuthStatusEvent extends AuthEvent {}

class LoginSubmittedEvent extends AuthEvent {
  final String email;
  final String password;
  final UserRole role;
  final bool rememberMe;

  const LoginSubmittedEvent({
    required this.email,
    required this.password,
    required this.role,
    this.rememberMe = true,
  });

  @override
  List<Object?> get props => [email, password, role, rememberMe];
}

class RegisterAdminSubmittedEvent extends AuthEvent {
  final String name;
  final String email;
  final String password;
  final String phone;
  final String companyName;
  final String employeeCode;
  final bool termsAccepted;

  const RegisterAdminSubmittedEvent({
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
    required this.companyName,
    required this.employeeCode,
    this.termsAccepted = true,
  });

  @override
  List<Object?> get props => [
        name,
        email,
        password,
        phone,
        companyName,
        employeeCode,
        termsAccepted,
      ];
}

class ForgotPasswordSubmittedEvent extends AuthEvent {
  final String email;
  const ForgotPasswordSubmittedEvent({required this.email});
  @override
  List<Object?> get props => [email];
}

class OtpSubmittedEvent extends AuthEvent {
  final String email;
  final String otp;
  const OtpSubmittedEvent({required this.email, required this.otp});
  @override
  List<Object?> get props => [email, otp];
}

class ResendPasswordOtpEvent extends AuthEvent {
  final String email;
  const ResendPasswordOtpEvent({required this.email});
  @override
  List<Object?> get props => [email];
}

class ResetPasswordSubmittedEvent extends AuthEvent {
  final String email;
  final String resetToken;
  final String newPassword;
  const ResetPasswordSubmittedEvent({
    required this.email,
    required this.resetToken,
    required this.newPassword,
  });
  @override
  List<Object?> get props => [email, resetToken, newPassword];
}

class EmailLoginOtpRequestedEvent extends AuthEvent {
  final String email;
  const EmailLoginOtpRequestedEvent({required this.email});
  @override
  List<Object?> get props => [email];
}

class EmailLoginOtpVerifiedEvent extends AuthEvent {
  final String email;
  final String otp;
  final bool rememberMe;
  const EmailLoginOtpVerifiedEvent({
    required this.email,
    required this.otp,
    this.rememberMe = true,
  });
  @override
  List<Object?> get props => [email, otp, rememberMe];
}

class ResendEmailLoginOtpEvent extends AuthEvent {
  final String email;
  const ResendEmailLoginOtpEvent({required this.email});
  @override
  List<Object?> get props => [email];
}

class LogoutEvent extends AuthEvent {}

class SessionExpiredEvent extends AuthEvent {}

class FetchProfileEvent extends AuthEvent {
  final bool showSkeleton;
  final Completer<void>? completer;
  const FetchProfileEvent({this.showSkeleton = false, this.completer});
  @override
  List<Object?> get props => [showSkeleton];
}

class UpdateProfileSubmittedEvent extends AuthEvent {
  final String name;
  final String email;
  final String phone;

  const UpdateProfileSubmittedEvent({
    required this.name,
    required this.email,
    required this.phone,
  });

  @override
  List<Object?> get props => [name, email, phone];
}

class UpdatePreferencesSubmittedEvent extends AuthEvent {
  final bool pushNotifications;
  final bool biometricLock;
  final bool darkMode;

  const UpdatePreferencesSubmittedEvent({
    required this.pushNotifications,
    required this.biometricLock,
    required this.darkMode,
  });

  @override
  List<Object?> get props => [pushNotifications, biometricLock, darkMode];
}

class UpdatePasswordSubmittedEvent extends AuthEvent {
  final String currentPassword;
  final String newPassword;

  const UpdatePasswordSubmittedEvent({
    required this.currentPassword,
    required this.newPassword,
  });

  @override
  List<Object?> get props => [currentPassword, newPassword];
}

// STATES
abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitialState extends AuthState {}

class AuthLoadingState extends AuthState {}

class AuthUnauthenticatedState extends AuthState {}

class AuthAuthenticatedState extends AuthState {
  final UserEntity user;
  const AuthAuthenticatedState(this.user);
  @override
  List<Object?> get props => [user];
}

class AuthOtpSentState extends AuthState {
  final String email;
  final int resendAfterSeconds;
  final bool isEmailLogin;
  final String? debugOtp;

  const AuthOtpSentState(
    this.email, {
    this.resendAfterSeconds = 60,
    this.isEmailLogin = false,
    this.debugOtp,
  });

  @override
  List<Object?> get props => [email, resendAfterSeconds, isEmailLogin, debugOtp];
}

class AuthRegistrationOtpPendingState extends AuthState {
  final String email;
  final UserEntity user;
  const AuthRegistrationOtpPendingState({required this.email, required this.user});
  @override
  List<Object?> get props => [email, user];
}

class AuthOtpVerifiedState extends AuthState {
  final String email;
  final String otp;
  final String resetToken;
  const AuthOtpVerifiedState({
    required this.email,
    required this.otp,
    this.resetToken = '',
  });
  @override
  List<Object?> get props => [email, otp, resetToken];
}

class AuthPasswordResetSuccessState extends AuthState {}

class AuthErrorState extends AuthState {
  final String message;
  const AuthErrorState(this.message);
  @override
  List<Object?> get props => [message];
}

class AuthProfileLoadingState extends AuthState {}

class AuthProfileErrorState extends AuthState {
  final String message;
  const AuthProfileErrorState(this.message);
  @override
  List<Object?> get props => [message];
}

class AuthProfileUpdatingState extends AuthState {}

class AuthProfileUpdatedState extends AuthState {
  final UserEntity user;
  final String message;
  const AuthProfileUpdatedState({
    required this.user,
    this.message = 'Profile updated successfully.',
  });
  @override
  List<Object?> get props => [user, message];
}

class AuthPreferencesUpdatedState extends AuthState {
  final UserEntity user;
  final String message;
  const AuthPreferencesUpdatedState({
    required this.user,
    this.message = 'Preferences updated successfully.',
  });
  @override
  List<Object?> get props => [user, message];
}

class AuthPasswordChangedState extends AuthState {
  final String message;
  const AuthPasswordChangedState({
    this.message = 'Password updated successfully.',
  });
  @override
  List<Object?> get props => [message];
}

class AuthProfileActionErrorState extends AuthState {
  final String message;
  const AuthProfileActionErrorState(this.message);
  @override
  List<Object?> get props => [message];
}

// BLOC
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final RegisterAdminUseCase? registerAdminUseCase;
  final ForgotPasswordUseCase forgotPasswordUseCase;
  final VerifyOtpUseCase verifyOtpUseCase;
  final ResendPasswordOtpUseCase? resendPasswordOtpUseCase;
  final ResetPasswordUseCase resetPasswordUseCase;
  final SendEmailLoginOtpUseCase? sendEmailLoginOtpUseCase;
  final VerifyEmailLoginOtpUseCase? verifyEmailLoginOtpUseCase;
  final ResendEmailLoginOtpUseCase? resendEmailLoginOtpUseCase;
  final LogoutUseCase logoutUseCase;
  final GetCurrentUserUseCase? getCurrentUserUseCase;
  final FetchProfileUseCase? fetchProfileUseCase;
  final UpdateProfileUseCase? updateProfileUseCase;
  final UpdatePreferencesUseCase? updatePreferencesUseCase;
  final UpdatePasswordUseCase? updatePasswordUseCase;

  UserEntity? currentUser;

  AuthBloc({
    required this.loginUseCase,
    this.registerAdminUseCase,
    required this.forgotPasswordUseCase,
    required this.verifyOtpUseCase,
    this.resendPasswordOtpUseCase,
    required this.resetPasswordUseCase,
    this.sendEmailLoginOtpUseCase,
    this.verifyEmailLoginOtpUseCase,
    this.resendEmailLoginOtpUseCase,
    required this.logoutUseCase,
    this.getCurrentUserUseCase,
    this.fetchProfileUseCase,
    this.updateProfileUseCase,
    this.updatePreferencesUseCase,
    this.updatePasswordUseCase,
  }) : super(AuthInitialState()) {
    on<CheckAuthStatusEvent>((event, emit) async {
      final user = await getCurrentUserUseCase?.call();
      currentUser = user;
      if (user != null) {
        emit(AuthAuthenticatedState(user));
      } else {
        emit(AuthUnauthenticatedState());
      }
    });

    on<FetchProfileEvent>((event, emit) async {
      try {
        if (fetchProfileUseCase == null) return;
        final existingUser = state is AuthAuthenticatedState
            ? (state as AuthAuthenticatedState).user
            : currentUser;

        if (existingUser == null || event.showSkeleton) {
          emit(AuthProfileLoadingState());
        }

        final result = await fetchProfileUseCase!();
        if (result.user != null) {
          currentUser = result.user;
          emit(AuthAuthenticatedState(result.user!));
        } else if (existingUser != null) {
          emit(AuthErrorState(result.failure?.message ?? 'Failed to refresh profile'));
          emit(AuthAuthenticatedState(existingUser));
        } else {
          emit(AuthProfileErrorState(result.failure?.message ?? 'Failed to load profile'));
        }
      } finally {
        if (event.completer?.isCompleted == false) {
          event.completer?.complete();
        }
      }
    });

    on<UpdateProfileSubmittedEvent>((event, emit) async {
      if (updateProfileUseCase == null) {
        emit(const AuthProfileActionErrorState('Profile service not initialized'));
        return;
      }
      emit(AuthProfileUpdatingState());
      final result = await updateProfileUseCase!(
        name: event.name,
        email: event.email,
        phone: event.phone,
      );
      if (result.user != null) {
        currentUser = result.user;
        emit(AuthProfileUpdatedState(user: result.user!));
        emit(AuthAuthenticatedState(result.user!));
      } else {
        emit(AuthProfileActionErrorState(result.failure?.message ?? 'Failed to update profile'));
        if (currentUser != null) {
          emit(AuthAuthenticatedState(currentUser!));
        }
      }
    });

    on<UpdatePreferencesSubmittedEvent>((event, emit) async {
      if (updatePreferencesUseCase == null) {
        emit(const AuthProfileActionErrorState('Preferences service not initialized'));
        return;
      }
      emit(AuthProfileUpdatingState());
      final result = await updatePreferencesUseCase!(
        pushNotifications: event.pushNotifications,
        biometricLock: event.biometricLock,
        darkMode: event.darkMode,
      );
      if (result.user != null) {
        currentUser = result.user;
        emit(AuthPreferencesUpdatedState(user: result.user!));
        emit(AuthAuthenticatedState(result.user!));
      } else {
        emit(AuthProfileActionErrorState(
          result.failure?.message ?? 'Failed to update preferences',
        ));
        if (currentUser != null) {
          emit(AuthAuthenticatedState(currentUser!));
        }
      }
    });

    on<UpdatePasswordSubmittedEvent>((event, emit) async {
      if (updatePasswordUseCase == null) {
        emit(const AuthProfileActionErrorState('Password service not initialized'));
        return;
      }
      emit(AuthProfileUpdatingState());
      final result = await updatePasswordUseCase!(
        currentPassword: event.currentPassword,
        newPassword: event.newPassword,
      );
      if (result.message != null) {
        emit(AuthPasswordChangedState(message: result.message!));
        if (currentUser != null) {
          emit(AuthAuthenticatedState(currentUser!));
        }
      } else {
        emit(AuthProfileActionErrorState(result.failure?.message ?? 'Failed to update password'));
        if (currentUser != null) {
          emit(AuthAuthenticatedState(currentUser!));
        }
      }
    });

    on<RegisterAdminSubmittedEvent>((event, emit) async {
      emit(AuthLoadingState());
      if (registerAdminUseCase != null) {
        final result = await registerAdminUseCase!(
          name: event.name,
          email: event.email,
          password: event.password,
          phone: event.phone,
          companyName: event.companyName,
          employeeCode: event.employeeCode,
          termsAccepted: event.termsAccepted,
        );
        if (result.user != null) {
          currentUser = result.user;
          emit(AuthAuthenticatedState(result.user!));
        } else {
          emit(AuthErrorState(result.failure?.message ?? 'Admin registration failed'));
        }
      } else {
        emit(const AuthErrorState('Registration service not initialized'));
      }
    });

    on<LoginSubmittedEvent>((event, emit) async {
      emit(AuthLoadingState());
      final result = await loginUseCase(
        email: event.email,
        password: event.password,
        role: event.role,
        rememberMe: event.rememberMe,
      );
      if (result.user != null) {
        currentUser = result.user;
        emit(AuthAuthenticatedState(result.user!));
      } else {
        emit(AuthErrorState(result.failure?.message ?? 'Authentication failed'));
      }
    });

    on<ForgotPasswordSubmittedEvent>((event, emit) async {
      emit(AuthLoadingState());
      final result = await forgotPasswordUseCase(email: event.email);
      if (result.success) {
        emit(AuthOtpSentState(
          event.email,
          resendAfterSeconds: result.resendAfterSeconds,
          isEmailLogin: false,
          debugOtp: result.debugOtp,
        ));
      } else {
        emit(AuthErrorState(result.failure?.message ?? 'Failed to send OTP'));
      }
    });

    on<OtpSubmittedEvent>((event, emit) async {
      emit(AuthLoadingState());
      final result = await verifyOtpUseCase(email: event.email, otp: event.otp);
      if (result.resetToken != null) {
        emit(AuthOtpVerifiedState(
          email: event.email,
          otp: event.otp,
          resetToken: result.resetToken!,
        ));
      } else {
        emit(AuthErrorState(result.failure?.message ?? 'Invalid OTP code'));
      }
    });

    on<ResendPasswordOtpEvent>((event, emit) async {
      if (resendPasswordOtpUseCase == null) {
        emit(const AuthErrorState('Resend OTP service not initialized'));
        return;
      }
      final result = await resendPasswordOtpUseCase!(email: event.email);
      if (result.success) {
        emit(AuthOtpSentState(
          event.email,
          resendAfterSeconds: result.resendAfterSeconds,
          isEmailLogin: false,
          debugOtp: result.debugOtp,
        ));
      } else {
        emit(AuthErrorState(result.failure?.message ?? 'Failed to resend OTP'));
      }
    });

    on<ResetPasswordSubmittedEvent>((event, emit) async {
      emit(AuthLoadingState());
      final result = await resetPasswordUseCase(
        email: event.email,
        resetToken: event.resetToken,
        newPassword: event.newPassword,
      );
      if (result.success) {
        emit(AuthPasswordResetSuccessState());
      } else {
        emit(AuthErrorState(result.failure?.message ?? 'Failed to reset password'));
      }
    });

    on<EmailLoginOtpRequestedEvent>((event, emit) async {
      if (sendEmailLoginOtpUseCase == null) {
        emit(const AuthErrorState('Email OTP login service not initialized'));
        return;
      }
      emit(AuthLoadingState());
      final result = await sendEmailLoginOtpUseCase!(email: event.email);
      if (result.success) {
        emit(AuthOtpSentState(
          event.email,
          resendAfterSeconds: result.resendAfterSeconds,
          isEmailLogin: true,
          debugOtp: result.debugOtp,
        ));
      } else {
        emit(AuthErrorState(result.failure?.message ?? 'Failed to send login OTP'));
      }
    });

    on<EmailLoginOtpVerifiedEvent>((event, emit) async {
      if (verifyEmailLoginOtpUseCase == null) {
        emit(const AuthErrorState('Email OTP verification service not initialized'));
        return;
      }
      emit(AuthLoadingState());
      final result = await verifyEmailLoginOtpUseCase!(
        email: event.email,
        otp: event.otp,
        rememberMe: event.rememberMe,
      );
      if (result.user != null) {
        currentUser = result.user;
        emit(AuthAuthenticatedState(result.user!));
      } else {
        emit(AuthErrorState(result.failure?.message ?? 'Invalid OTP code'));
      }
    });

    on<ResendEmailLoginOtpEvent>((event, emit) async {
      if (resendEmailLoginOtpUseCase == null) {
        emit(const AuthErrorState('Resend login OTP service not initialized'));
        return;
      }
      final result = await resendEmailLoginOtpUseCase!(email: event.email);
      if (result.success) {
        emit(AuthOtpSentState(
          event.email,
          resendAfterSeconds: result.resendAfterSeconds,
          isEmailLogin: true,
          debugOtp: result.debugOtp,
        ));
      } else {
        emit(AuthErrorState(result.failure?.message ?? 'Failed to resend login OTP'));
      }
    });

    on<LogoutEvent>((event, emit) async {
      emit(AuthLoadingState());
      await logoutUseCase();
      currentUser = null;
      emit(AuthUnauthenticatedState());
    });

    on<SessionExpiredEvent>((event, emit) {
      currentUser = null;
      emit(AuthUnauthenticatedState());
    });
  }
}
