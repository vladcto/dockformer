import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/auth_repository.dart';
import '../../data/session_storage.dart';
import '../../domain/auth_session.dart';

sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthUnauthenticated extends AuthState {
  final String? infoMessage;
  const AuthUnauthenticated({this.infoMessage});
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final AuthSession session;
  const AuthAuthenticated(this.session);
}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
}

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository repo;
  final AuthTokenHolder tokenHolder;
  final SessionStorage storage;

  AuthCubit({
    required this.repo,
    required this.tokenHolder,
    required this.storage,
  }) : super(const AuthInitial()) {
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final saved = await storage.read();
    if (saved != null) {
      tokenHolder.token = saved.token;
      emit(AuthAuthenticated(saved));
      return;
    }
    final s = await repo.currentSession();
    if (s != null) {
      tokenHolder.token = s.token;
      emit(AuthAuthenticated(s));
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> login(String email, String password) async {
    emit(const AuthLoading());
    try {
      final s = await repo.login(email: email, password: password);
      tokenHolder.token = s.token;
      await storage.save(s);
      emit(AuthAuthenticated(s));
    } on ApiException catch (e) {
      emit(AuthError(e.message));
    } catch (_) {
      emit(const AuthError('Что-то пошло не так'));
    }
  }

  Future<void> register(String email, String password) async {
    emit(const AuthLoading());
    try {
      final s = await repo.register(email: email, password: password);
      tokenHolder.token = s.token;
      await storage.save(s);
      emit(AuthAuthenticated(s));
    } on ApiException catch (e) {
      emit(AuthError(e.message));
    } catch (_) {
      emit(const AuthError('Не удалось зарегистрироваться'));
    }
  }

  Future<void> forgotPassword(String email) async {
    await repo.forgotPassword(email);
  }

  Future<void> logout() async {
    await repo.logout();
    await storage.clear();
    tokenHolder.token = null;
    emit(const AuthUnauthenticated());
  }

  void clearError() {
    if (state is AuthError) emit(const AuthUnauthenticated());
  }
}

