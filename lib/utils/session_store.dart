import 'package:shared_preferences/shared_preferences.dart';

class SessionStore {
  static final SessionStore instance = SessionStore._();
  SessionStore._();

  static const _keyEmail = 'user_email';

  Future<String?> get userEmail async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyEmail);
  }

  Future<void> setUserEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyEmail, email);
  }

  Future<void> removeUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyEmail);
  }
}
