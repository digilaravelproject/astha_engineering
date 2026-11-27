import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  final SharedPreferences sharedPreferences;

  LocalStorageService({required this.sharedPreferences});

  static const String _keyUserRole = 'user_role';
  static const String _keyUserId = 'user_id';
  static const String _keyUserProfile = 'user_profile';
  static const String _keyRememberMe = 'remember_me';
  static const String _keyTokenExpiresAt = 'token_expires_at';
  static const String _keyOfflineInspections = 'offline_inspections';

  Future<bool> saveUserRole(String role) async {
    return await sharedPreferences.setString(_keyUserRole, role);
  }

  String? getUserRole() {
    return sharedPreferences.getString(_keyUserRole);
  }

  Future<bool> saveUserId(String id) async {
    return await sharedPreferences.setString(_keyUserId, id);
  }

  String? getUserId() {
    return sharedPreferences.getString(_keyUserId);
  }

  Future<bool> saveUserProfile(Map<String, dynamic> profile) async {
    return await sharedPreferences.setString(_keyUserProfile, jsonEncode(profile));
  }

  Map<String, dynamic>? getUserProfile() {
    final raw = sharedPreferences.getString(_keyUserProfile);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    return null;
  }

  Future<bool> saveRememberMe(bool rememberMe) async {
    return await sharedPreferences.setBool(_keyRememberMe, rememberMe);
  }

  bool getRememberMe() {
    return sharedPreferences.getBool(_keyRememberMe) ?? true;
  }

  Future<bool> saveTokenExpiresAt(DateTime? expiresAt) async {
    if (expiresAt == null) {
      return await sharedPreferences.remove(_keyTokenExpiresAt);
    }
    return await sharedPreferences.setString(
      _keyTokenExpiresAt,
      expiresAt.toUtc().toIso8601String(),
    );
  }

  DateTime? getTokenExpiresAt() {
    final raw = sharedPreferences.getString(_keyTokenExpiresAt);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  bool isTokenExpired() {
    final expiresAt = getTokenExpiresAt();
    if (expiresAt == null) return false;
    return DateTime.now().toUtc().isAfter(expiresAt);
  }

  Future<bool> saveOfflineInspections(String data) async {
    return await sharedPreferences.setString(_keyOfflineInspections, data);
  }

  String? getOfflineInspections() {
    return sharedPreferences.getString(_keyOfflineInspections);
  }

  Future<bool> clearAll() async {
    return await sharedPreferences.clear();
  }
}
