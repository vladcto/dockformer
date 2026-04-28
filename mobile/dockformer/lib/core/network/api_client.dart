import 'package:dio/dio.dart';

class AuthTokenHolder {
  String? token;
}

class ApiClient {
  final Dio dio;
  final AuthTokenHolder tokenHolder;

  ApiClient({required this.dio, required this.tokenHolder}) {
    dio.options.connectTimeout = const Duration(seconds: 15);
    dio.options.receiveTimeout = const Duration(seconds: 30);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final t = tokenHolder.token;
          if (t != null) {
            options.headers['Authorization'] = 'Bearer $t';
          }
          handler.next(options);
        },
      ),
    );
  }

  factory ApiClient.create({String baseUrl = 'https://example.invalid'}) {
    final holder = AuthTokenHolder();
    final dio = Dio(BaseOptions(baseUrl: baseUrl));
    return ApiClient(dio: dio, tokenHolder: holder);
  }
}

