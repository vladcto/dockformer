import 'package:get_it/get_it.dart';

import '../core/network/api_client.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/data/http_auth_repository.dart';
import '../features/auth/data/mock_auth_repository.dart';
import '../features/auth/data/session_storage.dart';
import '../features/documents/data/documents_repository.dart';
import '../features/documents/data/http_documents_repository.dart';
import '../features/documents/data/mock_documents_repository.dart';
import '../features/form_fill/data/form_repository.dart';
import '../features/form_fill/data/http_form_repository.dart';
import '../features/form_fill/data/mock_form_repository.dart';
import 'config.dart';

final sl = GetIt.instance;

void setupDependencies() {
  final api = ApiClient.create(baseUrl: AppConfig.apiBaseUrl);
  sl
    ..registerSingleton<ApiClient>(api)
    ..registerSingleton<AuthTokenHolder>(api.tokenHolder)
    ..registerLazySingleton<SessionStorage>(() => SessionStorage());

  if (AppConfig.isMock) {
    sl
      ..registerLazySingleton<AuthRepository>(() => MockAuthRepository())
      ..registerLazySingleton<DocumentsRepository>(() => MockDocumentsRepository())
      ..registerLazySingleton<FormRepository>(
          () => MockFormRepository(sl<DocumentsRepository>()));
  } else {
    sl
      ..registerLazySingleton<AuthRepository>(() => HttpAuthRepository(sl()))
      ..registerLazySingleton<DocumentsRepository>(
          () => HttpDocumentsRepository(sl()))
      ..registerLazySingleton<FormRepository>(() => HttpFormRepository(sl()));
  }
}
