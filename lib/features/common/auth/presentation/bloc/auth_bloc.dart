import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/auth_usecases.dart';

// EVENTS
abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class LoginSubmittedEvent extends AuthEvent {
  final String email;
  final String password;
  final String roleCode;

  const LoginSubmittedEvent({
    required this.email,
    required this.password,
    required this.roleCode,
  });

  @override
  List<Object?> get props => [email, password, roleCode];
}

class RegisterAdminSubmittedEvent extends AuthEvent {
  final String name;
  final String email;
  final String password;
  final String phone;
  final String companyName;
  final String employeeCode;

  const RegisterAdminSubmittedEvent({
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
    required this.companyName,
    required this.employeeCode,
  });

  @override
  List<Object?> get props => [name, email, password, phone, companyName, employeeCode];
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

class ResetPasswordSubmittedEvent extends AuthEvent {
  final String email;
  final String newPassword;
  const ResetPasswordSubmittedEvent({required this.email, required this.newPassword});
  @override
  List<Object?> get props => [email, newPassword];
}

class LogoutEvent extends AuthEvent {}

// STATES
abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitialState extends AuthState {}

class AuthLoadingState extends AuthState {}

class AuthAuthenticatedState extends AuthState {
  final UserEntity user;
  const AuthAuthenticatedState(this.user);
  @override
  List<Object?> get props => [user];
}

class AuthOtpSentState extends AuthState {
  final String email;
  const AuthOtpSentState(this.email);
  @override
  List<Object?> get props => [email];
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
  const AuthOtpVerifiedState({required this.email, required this.otp});
  @override
  List<Object?> get props => [email, otp];
}

class AuthPasswordResetSuccessState extends AuthState {}

class AuthErrorState extends AuthState {
  final String message;
  const AuthErrorState(this.message);
  @override
  List<Object?> get props => [message];
}

// BLOC
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final RegisterAdminUseCase? registerAdminUseCase;
  final ForgotPasswordUseCase forgotPasswordUseCase;
  final VerifyOtpUseCase verifyOtpUseCase;
  final ResetPasswordUseCase resetPasswordUseCase;
  final LogoutUseCase logoutUseCase;

  AuthBloc({
    required this.loginUseCase,
    this.registerAdminUseCase,
    required this.forgotPasswordUseCase,
    required this.verifyOtpUseCase,
    required this.resetPasswordUseCase,
    required this.logoutUseCase,
  }) : super(AuthInitialState()) {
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
        );
        if (result.user != null) {
          emit(AuthRegistrationOtpPendingState(email: event.email, user: result.user!));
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
        roleCode: event.roleCode,
      );
      if (result.user != null) {
        emit(AuthAuthenticatedState(result.user!));
      } else {
        emit(AuthErrorState(result.failure?.message ?? 'Authentication failed'));
      }
    });

    on<ForgotPasswordSubmittedEvent>((event, emit) async {
      emit(AuthLoadingState());
      final result = await forgotPasswordUseCase(email: event.email);
      if (result.success) {
        emit(AuthOtpSentState(event.email));
      } else {
        emit(AuthErrorState(result.failure?.message ?? 'Failed to send OTP'));
      }
    });

    on<OtpSubmittedEvent>((event, emit) async {
      emit(AuthLoadingState());
      final result = await verifyOtpUseCase(email: event.email, otp: event.otp);
      if (result.success) {
        emit(AuthOtpVerifiedState(email: event.email, otp: event.otp));
      } else {
        emit(AuthErrorState(result.failure?.message ?? 'Invalid OTP code'));
      }
    });

    on<ResetPasswordSubmittedEvent>((event, emit) async {
      emit(AuthLoadingState());
      final result = await resetPasswordUseCase(
        email: event.email,
        newPassword: event.newPassword,
      );
      if (result.success) {
        emit(AuthPasswordResetSuccessState());
      } else {
        emit(AuthErrorState(result.failure?.message ?? 'Failed to reset password'));
      }
    });

    on<LogoutEvent>((event, emit) async {
      await logoutUseCase();
      emit(AuthInitialState());
    });
  }
}
