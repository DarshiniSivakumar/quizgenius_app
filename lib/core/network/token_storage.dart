import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// Handles persistent storage of JWT token and user info.
///
/// Uses [shared_preferences] so the user stays logged in across app restarts.
/// Stores both the JWT token and basic user info (id, name, email) to avoid
/// needing a network call just to show the user's name on app launch.
class TokenStorage {
  static const String _tokenKey = 'auth_token';
  static const String _userInfoKey = 'user_info';

  /// Saves the JWT token to persistent storage.
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  /// Retrieves the stored JWT token, or null if not logged in.
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Clears the stored JWT token (used on logout).
  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  /// Saves user info (id, name, email) alongside the token.
  ///
  /// Expects a map with keys: 'id', 'name', 'email'.
  /// This is stored as JSON so we can reconstruct the user on app restart
  /// without hitting the network.
  Future<void> saveUserInfo(Map<String, dynamic> userInfo) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userInfoKey, jsonEncode(userInfo));
  }

  /// Retrieves the stored user info, or null if not logged in.
  ///
  /// Returns a map with keys: 'id', 'name', 'email'.
  Future<Map<String, dynamic>?> getUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final userInfoJson = prefs.getString(_userInfoKey);
    if (userInfoJson == null) return null;
    return jsonDecode(userInfoJson) as Map<String, dynamic>;
  }

  /// Clears the stored user info (used on logout).
  Future<void> clearUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userInfoKey);
  }

  /// Clears all stored auth data (token + user info).
  /// Used on logout to ensure a clean slate.
  Future<void> clearAll() async {
    await clearToken();
    await clearUserInfo();
  }
}
