import 'package:astha_engineering/shared/models/user_role.dart';
import 'user_model.dart';

/// Auth payload model shared by `/auth/login`, `/admin/auth/email-login/verify-otp`,
/// and `/admin/auth/signup`.
class AuthResponseModel {
  final bool success;
  final String message;
  final UserModel user;
  final UserRole role;
  final String token;
  final String tokenType;
  final int? expiresInDays;

  const AuthResponseModel({
    this.success = true,
    this.message = '',
    required this.user,
    required this.role,
    required this.token,
    this.tokenType = 'Bearer',
    this.expiresInDays,
  });

  factory AuthResponseModel.fromJson(
    Map<String, dynamic> json, {
    String? fallbackRole,
    String? fallbackToken,
  }) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final rawUser = data['user'] ?? data['admin'] ?? data['account'] ?? data;
    final userMap = rawUser is Map<String, dynamic> ? rawUser : <String, dynamic>{};
    final roleHint = (data['role'] ?? userMap['role'] ?? fallbackRole ?? UserRole.admin.code).toString();
    final parsedUser = UserModel.fromJson(userMap, fallbackRole: roleHint);

    return AuthResponseModel(
      success: json['success'] == true || !json.containsKey('success'),
      message: (json['message'] ?? '').toString(),
      user: parsedUser,
      role: UserRole.fromCode(roleHint),
      token: (data['token'] ?? fallbackToken ?? '').toString(),
      tokenType: (data['token_type'] ?? 'Bearer').toString(),
      expiresInDays: data['expires_in_days'] is num ? (data['expires_in_days'] as num).toInt() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': {
        'user': user.toJson(),
        'role': role.code,
        'token': token,
        'token_type': tokenType,
        if (expiresInDays != null) 'expires_in_days': expiresInDays,
      },
    };
  }
}
