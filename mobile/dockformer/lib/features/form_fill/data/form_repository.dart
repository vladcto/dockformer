import '../domain/fill_result.dart';

abstract class FormRepository {
  Future<FillResult> fill({
    required String templateName,
    required int templateSizeBytes,
    required List<String> documentIds,
    String? templatePath,
  });
}
