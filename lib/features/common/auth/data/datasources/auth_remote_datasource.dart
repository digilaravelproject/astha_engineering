import 'package:dio/dio.dart';

import 'package:astha_engineering/core/constants/api_endpoints.dart';
import 'package:astha_engineering/core/constants/app_constants.dart';
import 'package:astha_engineering/core/errors/exceptions.dart';
import 'package:astha_engineering/core/network/api_client.dart';
import 'package:astha_engineering/core/network/response_model.dart';
import 'package:astha_engineering/shared/models/user_role.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthResponseModel> login({
    required String email,
    required String password,
    required UserRole role,
  });

  Future<AuthResponseModel> registerAdmin({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String companyName,
    required String employeeCode,
    bool termsAccepted = true,
  });

  Future<({bool success, int resendAfterSeconds, String? debugOtp})> forgotPassword({
    required String email,
  });

  Future<String> verifyOtp({
    required String email,
    required String otp,
  });

  Future<({bool success, int resendAfterSeconds, String? debugOtp})> resendPasswordOtp({
    required String email,
  });

  Future<bool> resetPassword({
    required String email,
    required String resetToken,
    required String newPassword,
  });

  Future<({bool success, int resendAfterSeconds, String? debugOtp})> sendEmailLoginOtp({
    required String email,
  });

  Future<AuthResponseModel> verifyEmailLoginOtp({
    required String email,
    required String otp,
  });

  Future<({bool success, int resendAfterSeconds, String? debugOtp})> resendEmailLoginOtp({
    required String email,
  });

  Future<UserModel> getProfile();

  Future<UserModel> updateProfile({
    required String name,
    required String email,
    required String phone,
  });

  Future<({bool pushNotifications, bool biometricLock, bool darkMode})> updatePreferences({
    required bool pushNotifications,
    required bool biometricLock,
    required bool darkMode,
  });

  Future<String> updatePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<bool> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;

  AuthRemoteDataSourceImpl({required this.apiClient});

  Options get _publicOptions => Options(headers: {'no_auth': true});

  String _extractErrorMessage(ResponseModel response) {
    if (response.errors != null && response.errors!.isNotEmpty) {
      final firstMsg = response.errors!.first.message;
      if (firstMsg != null && firstMsg.trim().isNotEmpty) {
        return firstMsg.trim();
      }
    }
    return response.message;
  }

  AuthResponseModel _parseAuthResponse(
    ResponseModel response, {
    String fallbackRole = 'admin',
  }) {
    final body = response.body is Map<String, dynamic>
        ? response.body as Map<String, dynamic>
        : <String, dynamic>{};

    final hasUserObject = body['user'] is Map<String, dynamic> ||
        body['admin'] is Map<String, dynamic> ||
        body['account'] is Map<String, dynamic> ||
        body['data'] is Map<String, dynamic> ||
        body.containsKey('email') ||
        body.containsKey('full_name') ||
        body.containsKey('mobile_number');
    if (!hasUserObject) {
      throw const ServerException(message: 'Invalid user payload from server.');
    }

    final authResponse = AuthResponseModel.fromJson(
      body,
      fallbackRole: fallbackRole,
      fallbackToken: response.token,
    );
    if (authResponse.token.isEmpty) {
      throw const ServerException(message: 'Authentication token missing in response.');
    }

    return authResponse;
  }

  int _parseResendAfter(ResponseModel response) {
    if (response.body is Map<String, dynamic>) {
      final raw = (response.body as Map<String, dynamic>)['resend_after_seconds'];
      if (raw is int) return raw;
      if (raw is num) return raw.toInt();
      if (raw is String) return int.tryParse(raw) ?? 60;
    }
    return 60;
  }

  String? _parseDebugOtp(ResponseModel response) {
    if (!AppConstants.showDebugOtp) return null;
    if (response.body is Map<String, dynamic>) {
      final raw = (response.body as Map<String, dynamic>)['debug_otp']?.toString().trim();
      if (raw != null && raw.isNotEmpty) return raw;
    }
    return null;
  }

  @override
  Future<AuthResponseModel> login({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    final response = await apiClient.post(
      ApiEndpoints.login,
      data: {
        'email': email,
        'password': password,
        'account_type': role.accountType,
      },
      options: _publicOptions,
    );

    if (!response.isSuccess) {
      throw ServerException(
        message: _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    return _parseAuthResponse(response, fallbackRole: role.code);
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
    final response = await apiClient.post(
      ApiEndpoints.adminSignup,
      data: {
        'name': name,
        'enterprise_name': companyName,
        'employee_license_code': employeeCode,
        'email': email,
        'phone': phone,
        'password': password,
        'password_confirmation': password,
        'terms_accepted': termsAccepted,
      },
      options: _publicOptions,
    );

    if (!response.isSuccess) {
      throw ServerException(
        message: _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    return _parseAuthResponse(response, fallbackRole: UserRole.admin.code);
  }

  @override
  Future<({bool success, int resendAfterSeconds, String? debugOtp})> forgotPassword({
    required String email,
  }) async {
    final response = await apiClient.post(
      ApiEndpoints.forgotPassword,
      data: {'email': email},
      options: _publicOptions,
    );

    if (!response.isSuccess) {
      throw ServerException(
        message: _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    return (
      success: true,
      resendAfterSeconds: _parseResendAfter(response),
      debugOtp: _parseDebugOtp(response),
    );
  }

  @override
  Future<String> verifyOtp({
    required String email,
    required String otp,
  }) async {
    final response = await apiClient.post(
      ApiEndpoints.passwordVerifyOtp,
      data: {
        'email': email,
        'otp': otp,
      },
      options: _publicOptions,
    );

    if (!response.isSuccess) {
      throw ServerException(
        message: _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    final body = response.body is Map<String, dynamic>
        ? response.body as Map<String, dynamic>
        : <String, dynamic>{};
    final resetToken = (body['reset_token'] ?? '').toString();
    if (resetToken.isEmpty) {
      throw const ServerException(message: 'Reset token missing in verification response.');
    }
    return resetToken;
  }

  @override
  Future<({bool success, int resendAfterSeconds, String? debugOtp})> resendPasswordOtp({
    required String email,
  }) async {
    final response = await apiClient.post(
      ApiEndpoints.passwordResendOtp,
      data: {'email': email},
      options: _publicOptions,
    );

    if (!response.isSuccess) {
      throw ServerException(
        message: _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    return (
      success: true,
      resendAfterSeconds: _parseResendAfter(response),
      debugOtp: _parseDebugOtp(response),
    );
  }

  @override
  Future<bool> resetPassword({
    required String email,
    required String resetToken,
    required String newPassword,
  }) async {
    final response = await apiClient.post(
      ApiEndpoints.passwordReset,
      data: {
        'email': email,
        'reset_token': resetToken,
        'password': newPassword,
        'password_confirmation': newPassword,
      },
      options: _publicOptions,
    );

    if (!response.isSuccess) {
      throw ServerException(
        message: _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    return true;
  }

  @override
  Future<({bool success, int resendAfterSeconds, String? debugOtp})> sendEmailLoginOtp({
    required String email,
  }) async {
    final response = await apiClient.post(
      ApiEndpoints.emailLogin,
      data: {'email': email},
      options: _publicOptions,
    );

    if (!response.isSuccess) {
      throw ServerException(
        message: _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    return (
      success: true,
      resendAfterSeconds: _parseResendAfter(response),
      debugOtp: _parseDebugOtp(response),
    );
  }

  @override
  Future<AuthResponseModel> verifyEmailLoginOtp({
    required String email,
    required String otp,
  }) async {
    final response = await apiClient.post(
      ApiEndpoints.emailLoginVerifyOtp,
      data: {
        'email': email,
        'otp': otp,
      },
      options: _publicOptions,
    );

    if (!response.isSuccess) {
      throw ServerException(
        message: _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    return _parseAuthResponse(response, fallbackRole: UserRole.admin.code);
  }

  @override
  Future<({bool success, int resendAfterSeconds, String? debugOtp})> resendEmailLoginOtp({
    required String email,
  }) async {
    final response = await apiClient.post(
      ApiEndpoints.emailLoginResendOtp,
      data: {'email': email},
      options: _publicOptions,
    );

    if (!response.isSuccess) {
      throw ServerException(
        message: _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    return (
      success: true,
      resendAfterSeconds: _parseResendAfter(response),
      debugOtp: _parseDebugOtp(response),
    );
  }

  @override
  Future<UserModel> getProfile() async {
    final response = await apiClient.get(ApiEndpoints.me);
    if (!response.isSuccess) {
      throw ServerException(
        message: _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    final body = response.body is Map<String, dynamic>
        ? response.body as Map<String, dynamic>
        : <String, dynamic>{};
    final rawUser = body['user'] ?? body['admin'] ?? body['account'] ?? body;
    if (rawUser is! Map<String, dynamic>) {
      throw const ServerException(message: 'Invalid profile payload from server.');
    }

    final roleHint = (body['role'] ?? rawUser['role'])?.toString();
    return UserModel.fromJson(rawUser, fallbackRole: roleHint);
  }

  @override
  Future<UserModel> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    final response = await apiClient.patch(
      ApiEndpoints.adminProfile,
      data: {
        'name': name,
        'email': email,
        'phone': phone,
      },
    );

    if (!response.isSuccess) {
      throw ServerException(
        message: _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    final body = response.body is Map<String, dynamic>
        ? response.body as Map<String, dynamic>
        : <String, dynamic>{};
    final rawUser = body['account'] ?? body['user'] ?? body;
    if (rawUser is! Map<String, dynamic>) {
      throw const ServerException(message: 'Invalid profile response from server.');
    }

    final merged = Map<String, dynamic>.from(rawUser);
    merged.putIfAbsent('role', () => body['role'] ?? UserRole.admin.code);
    merged.putIfAbsent(
      'profile_image_path',
      () => body['profile_image_path'] ?? body['profile_image_url'],
    );
    return UserModel.fromJson(merged, fallbackRole: body['role']?.toString());
  }

  @override
  Future<({bool pushNotifications, bool biometricLock, bool darkMode})> updatePreferences({
    required bool pushNotifications,
    required bool biometricLock,
    required bool darkMode,
  }) async {
    final response = await apiClient.patch(
      ApiEndpoints.adminPreferences,
      data: {
        'push_notifications': pushNotifications,
        'biometric_lock': biometricLock,
        'dark_mode': darkMode,
      },
    );

    if (!response.isSuccess) {
      throw ServerException(
        message: _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    final body = response.body is Map<String, dynamic>
        ? response.body as Map<String, dynamic>
        : <String, dynamic>{};
    return (
      pushNotifications: body['push_notifications'] is bool
          ? body['push_notifications'] as bool
          : pushNotifications,
      biometricLock: body['biometric_lock'] is bool
          ? body['biometric_lock'] as bool
          : biometricLock,
      darkMode: body['dark_mode'] is bool ? body['dark_mode'] as bool : darkMode,
    );
  }

  @override
  Future<String> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await apiClient.patch(
      ApiEndpoints.adminPassword,
      data: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirmation': newPassword,
      },
    );

    if (!response.isSuccess) {
      throw ServerException(
        message: _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    return response.message;
  }

  @override
  Future<bool> logout() async {
    final response = await apiClient.post(ApiEndpoints.logout);
    if (!response.isSuccess) {
      throw ServerException(
        message: _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }
    return true;
  }
}
