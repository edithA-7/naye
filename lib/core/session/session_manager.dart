import 'package:shared_preferences/shared_preferences.dart';
import 'package:starshot/core/session/session.dart';
import 'package:starshot/core/session/user_role.dart';

class SessionManager {
  static const String _keyUserId = 'session_user_id';
  static const String _keyRole = 'session_user_rol';

  Future<Session?> getSession() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt(_keyUserId);
    final roleValue = prefs.getString(_keyRole);
    if (userId == null || roleValue == null) return null;

    return Session(
      userId: userId,
      role: parseUserRole(roleValue),
    );
  }

  Future<void> saveSession({
    required int userId,
    required UserRole role,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyUserId, userId);
    await prefs.setString(_keyRole, role.name);
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyRole);
  }
}
