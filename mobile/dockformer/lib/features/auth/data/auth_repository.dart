import '../domain/auth_session.dart';

abstract class AuthRepository {
  Future<AuthSession?> currentSession();
  Future<AuthSession> login({required String email, required String password});
  Future<AuthSession> register({required String email, required String password});
  Future<void> forgotPassword(String email);
  Future<void> logout();
}
