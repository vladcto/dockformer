import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:media_store_plus/media_store_plus.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/fill_result.dart';
import 'form_repository.dart';

class HttpFormRepository implements FormRepository {
  final ApiClient api;
  HttpFormRepository(this.api);

  @override
  Future<FillResult> fill({
    required String templateName,
    required int templateSizeBytes,
    required List<String> documentIds,
    String? templatePath,
  }) async {
    if (templatePath == null) {
      throw const ApiException('Нет пути к шаблону');
    }
    try {
      final form = FormData();
      form.files.add(MapEntry(
        'template',
        await MultipartFile.fromFile(templatePath, filename: templateName),
      ));
      for (final id in documentIds) {
        form.fields.add(MapEntry('documentIds', id));
      }
      final res = await api.dio.post<List<int>>(
        '/forms/fill',
        data: form,
        options: Options(
          responseType: ResponseType.bytes,
          receiveTimeout: const Duration(minutes: 5),
          sendTimeout: const Duration(minutes: 2),
        ),
      );

      final headers = res.headers;
      final filled = int.tryParse(headers.value('x-filled-count') ?? '') ?? 0;
      final missingRaw = Uri.decodeComponent(headers.value('x-missing') ?? '');
      final missing = missingRaw.isEmpty ? <String>[] : missingRaw.split(',');
      final fileName = _parseFileName(headers.value('content-disposition')) ??
          _defaultName(templateName);

      final bytes = Uint8List.fromList(res.data ?? const []);
      final localPath = await _saveBytes(bytes, fileName);

      return FillResult(
        fileName: fileName,
        filledCount: filled,
        missing: missing,
        localPath: localPath,
      );
    } on DioException catch (e) {
      throw ApiException('Не удалось заполнить шаблон',
          statusCode: e.response?.statusCode);
    }
  }

  String? _parseFileName(String? disposition) {
    if (disposition == null) return null;
    final m = RegExp(r"filename\*=UTF-8''([^;]+)").firstMatch(disposition);
    if (m != null) return Uri.decodeComponent(m.group(1)!.trim());
    final m2 = RegExp(r'filename="?([^";]+)"?').firstMatch(disposition);
    return m2?.group(1)?.trim();
  }

  String _defaultName(String templateName) =>
      templateName.replaceAll('.docx', '_filled.docx');

  Future<String> _saveBytes(Uint8List bytes, String fileName) async {
    if (Platform.isAndroid) {
      final tempDir = await getTemporaryDirectory();
      final tempPath = '${tempDir.path}/$fileName';
      final tempFile = File(tempPath);
      await tempFile.writeAsBytes(bytes, flush: true);

      try {
        await MediaStore.ensureInitialized();
        MediaStore.appFolder = 'Doc2Form';
        await MediaStore().saveFile(
          tempFilePath: tempPath,
          dirType: DirType.download,
          dirName: DirName.download,
        );
      } catch (_) {}
      return tempPath;
    }

    final docs = await getApplicationDocumentsDirectory();
    final path = '${docs.path}/$fileName';
    await File(path).writeAsBytes(bytes, flush: true);
    return path;
  }
}
