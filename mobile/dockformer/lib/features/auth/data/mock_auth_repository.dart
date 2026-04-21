import '../../../core/network/api_exception.dart';
import '../domain/auth_session.dart';
import 'auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  AuthSession? _session;

  @override
  Future<AuthSession?> currentSession() async => _session;

  @override
  Future<AuthSession> login({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (email == 'wrong@x' || password.isEmpty) {
      throw const ApiException('Неверный email или пароль', statusCode: 401);
    }
    _session = AuthSession(token: 'mock-token', email: email);
    return _session!;
  }

  @override
  Future<AuthSession> register({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    _session = AuthSession(token: 'mock-token', email: email);
    return _session!;
  }

  @override
  Future<void> forgotPassword(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<void> logout() async {
    _session = null;
  }
}
