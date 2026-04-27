import 'dart:async';

import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/dto_mappers.dart';
import '../domain/document.dart';
import '../domain/field.dart';
import 'documents_repository.dart';

class HttpDocumentsRepository implements DocumentsRepository {
  final ApiClient api;
  final _controller = StreamController<List<Document>>.broadcast();
  Timer? _pollTimer;
  int _watchers = 0;

  HttpDocumentsRepository(this.api) {
    _controller.onListen = _onListen;
    _controller.onCancel = _onCancel;
  }

  Dio get _dio => api.dio;

  void _onListen() {
    _watchers++;
    if (_watchers == 1) {
      _refreshOnce();
      _pollTimer =
          Timer.periodic(const Duration(seconds: 4), (_) => _refreshOnce());
    }
  }

  void _onCancel() {
    _watchers--;
    if (_watchers == 0) {
      _pollTimer?.cancel();
      _pollTimer = null;
    }
  }

  Future<void> _refreshOnce() async {
    try {
      final items = await list();
      _controller.add(items);
    } catch (_) {}
  }

  @override
  Stream<List<Document>> watch() => _controller.stream;

  @override
  Future<List<Document>> list() async {
    try {
      final res = await _dio.get('/documents');
      final data = res.data as List;
      return data
          .map((e) => documentFromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException('Не удалось загрузить документы',
          statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<Document> getById(String id) async {
    try {
      final res = await _dio.get('/documents/$id');
      return documentFromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException('Документ не найден',
          statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<Document> upload(
      {required String fileName, required int sizeBytes, String? path}) async {
    if (path == null) {
      throw const ApiException('Нет пути к файлу для загрузки');
    }
    try {
      final form = FormData.fromMap({
        'file': await MultipartFile.fromFile(path, filename: fileName),
      });
      final res = await _dio.post('/documents', data: form);
      final id = res.data['id'].toString();
      _refreshOnce();
      return getById(id);
    } on DioException catch (e) {
      throw ApiException('Не удалось загрузить документ',
          statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<Document> update(
      {required String id, String? name, List<DocField>? fields}) async {
    try {
      final body = <String, dynamic>{};
      if (name != null) body['name'] = name;
      if (fields != null) {
        body['fields'] =
            fields.map((f) => {'key': f.key, 'value': f.value}).toList();
      }
      final res = await _dio.put('/documents/$id', data: body);
      final updated = documentFromJson(res.data as Map<String, dynamic>);
      _refreshOnce();
      return updated;
    } on DioException catch (e) {
      throw ApiException('Не удалось сохранить',
          statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      await _dio.delete('/documents/$id');
      _refreshOnce();
    } on DioException catch (e) {
      throw ApiException('Не удалось удалить',
          statusCode: e.response?.statusCode);
    }
  }
}
