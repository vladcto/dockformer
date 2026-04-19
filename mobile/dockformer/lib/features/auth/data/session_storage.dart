import 'package:shared_preferences/shared_preferences.dart';

import '../domain/auth_session.dart';

class SessionStorage {
  static const _kToken = 'auth.token';
  static const _kEmail = 'auth.email';

  Future<AuthSession?> read() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_kToken);
    final email = prefs.getString(_kEmail);
    if (token == null || email == null) return null;
    return AuthSession(token: token, email: email);
  }

  Future<void> save(AuthSession s) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kToken, s.token);
    await prefs.setString(_kEmail, s.email);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kToken);
    await prefs.remove(_kEmail);
  }
}
