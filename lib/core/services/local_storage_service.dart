import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  final SharedPreferences sharedPreferences;

  LocalStorageService({required this.sharedPreferences});

  static const String _keyToken = 'auth_token';
  static const String _keyUserRole = 'user_role';
  static const String _keyUserId = 'user_id';
  static const String _keyOfflineInspections = 'offline_inspections';

  Future<bool> saveAuthToken(String token) async {
    return await sharedPreferences.setString(_keyToken, token);
  }

  String? getAuthToken() {
    return sharedPreferences.getString(_keyToken);
  }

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
