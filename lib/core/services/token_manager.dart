import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Securely manages the Bearer auth token and optional remembered login credentials
/// using encrypted storage (`FlutterSecureStorage`).
class TokenManager {
  TokenManager._();

  static const String _tokenKey = 'auth_token';
  static const String _rememberedEmailKey = 'remembered_email';
  static const String _rememberedPasswordKey = 'remembered_password';
  static const String _rememberedRoleKey = 'remembered_role';

  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();

  static Future<String> getToken() async {
    try {
      return await _secureStorage.read(key: _tokenKey) ?? '';
    } catch (_) {
      try {
        await _secureStorage.deleteAll();
      } catch (_) {}
      return '';
    }
  }

  static Future<void> saveToken(String token) async {
    try {
      await _secureStorage.write(key: _tokenKey, value: token);
    } catch (_) {
      try {
        await _secureStorage.deleteAll();
        await _secureStorage.write(key: _tokenKey, value: token);
      } catch (_) {}
    }
  }

  static Future<void> clearToken() async {
    try {
      await _secureStorage.delete(key: _tokenKey);
    } catch (_) {
      try {
        await _secureStorage.deleteAll();
      } catch (_) {}
    }
  }

  static Future<void> saveRememberedCredentials({
    required String email,
    required String password,
    required String roleCode,
  }) async {
    try {
      await _secureStorage.write(key: _rememberedEmailKey, value: email);
      await _secureStorage.write(key: _rememberedPasswordKey, value: password);
      await _secureStorage.write(key: _rememberedRoleKey, value: roleCode);
    } catch (_) {}
  }

  static Future<({String email, String password, String roleCode})?>
      getRememberedCredentials() async {
    try {
      final email = await _secureStorage.read(key: _rememberedEmailKey) ?? '';
      final password =
          await _secureStorage.read(key: _rememberedPasswordKey) ?? '';
      final roleCode =
          await _secureStorage.read(key: _rememberedRoleKey) ?? 'admin';
      if (email.isEmpty || password.isEmpty) return null;
      return (email: email, password: password, roleCode: roleCode);
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearRememberedCredentials() async {
    try {
      await _secureStorage.delete(key: _rememberedEmailKey);
      await _secureStorage.delete(key: _rememberedPasswordKey);
      await _secureStorage.delete(key: _rememberedRoleKey);
    } catch (_) {}
  }
}
