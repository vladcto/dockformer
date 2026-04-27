import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/dto_mappers.dart';
import '../domain/auth_session.dart';
import 'auth_repository.dart';

class HttpAuthRepository implements AuthRepository {
  final ApiClient api;
  AuthSession? _session;

  HttpAuthRepository(this.api);

  Dio get _dio => api.dio;

  @override
  Future<AuthSession?> currentSession() async => _session;

  @override
  Future<AuthSession> login({required String email, required String password}) async {
    try {
      final res = await _dio.post('/auth/login',
          data: {'email': email, 'password': password});
      final s = authSessionFromJson(res.data as Map<String, dynamic>);
      _session = s;
      api.tokenHolder.token = s.token;
      return s;
    } on DioException catch (e) {
      throw ApiException(
        _extractMessage(e, fallback: 'Не удалось войти'),
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<AuthSession> register({required String email, required String password}) async {
    try {
      final res = await _dio.post('/auth/register',
          data: {'email': email, 'password': password});
      final s = authSessionFromJson(res.data as Map<String, dynamic>);
      _session = s;
      api.tokenHolder.token = s.token;
      return s;
    } on DioException catch (e) {
      throw ApiException(
        _extractMessage(e, fallback: 'Не удалось зарегистрироваться'),
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> forgotPassword(String email) async {
    try {
      await _dio.post('/auth/forgot-password', data: {'email': email});
    } on DioException {
      // best-effort
    }
  }

  @override
  Future<void> logout() async {
    _session = null;
    api.tokenHolder.token = null;
  }
}

String _extractMessage(DioException e, {required String fallback}) {
  final code = e.response?.statusCode;
  final data = e.response?.data;

  // FastAPI: validation 422 → detail: [{loc, msg, type}, ...]
  if (data is Map && data['detail'] is List) {
    final entries = (data['detail'] as List).whereType<Map>().toList();
    for (final m in entries) {
      final loc = (m['loc'] as List?)?.map((e) => e.toString()).toList() ?? [];
      final msg = (m['msg'] ?? '').toString();
      if (loc.contains('email') ||
          msg.toLowerCase().contains('email') ||
          msg.toLowerCase().contains('@-sign')) {
        return 'Введите корректный email — он должен заканчиваться на валидный домен (например, .com или .ru).';
      }
      if (loc.contains('password')) {
        return 'Пароль слишком короткий — нужен минимум 4 символа.';
      }
    }
    final msgs = entries
        .map((m) => (m['msg'] ?? '').toString())
        .where((s) => s.isNotEmpty)
        .toList();
    if (msgs.isNotEmpty) return msgs.join('\n');
  }
  // FastAPI: HTTPException → detail: "..."
  if (data is Map && data['detail'] is String) {
    return _translate(data['detail'] as String);
  }
  if (data is Map && data['message'] is String) {
    return data['message'] as String;
  }

  switch (code) {
    case 401:
      return 'Неверный email или пароль';
    case 409:
      return 'Email уже зарегистрирован';
    case 422:
      return 'Проверьте корректность данных';
    case 500:
      return 'Сервер недоступен, попробуйте позже';
  }

  if (e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.connectionError) {
    return 'Нет связи с сервером';
  }

  return fallback;
}

String _translate(String backendMsg) {
  switch (backendMsg) {
    case 'Email already registered':
      return 'Email уже зарегистрирован';
    case 'Invalid email or password':
      return 'Неверный email или пароль';
    default:
      return backendMsg;
  }
}
