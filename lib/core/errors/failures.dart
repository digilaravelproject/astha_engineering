import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final int? statusCode;

  const Failure(this.message, [this.statusCode]);

  @override
  List<Object?> get props => [message, statusCode];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'A server error occurred. Please try again.']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection detected. Offline mode active.']);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Invalid credentials or session expired.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'Please check the entered values.']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Failed to load local cached data.']);
}
