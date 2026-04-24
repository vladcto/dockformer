import '../../documents/data/documents_repository.dart';
import '../domain/fill_result.dart';
import 'form_repository.dart';

class MockFormRepository implements FormRepository {
  final DocumentsRepository documents;
  MockFormRepository(this.documents);

  @override
  Future<FillResult> fill({
    required String templateName,
    required int templateSizeBytes,
    required List<String> documentIds,
    String? templatePath,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final ts = DateTime.now();
    final outName =
        '${templateName.replaceAll('.docx', '')}_filled_${ts.year}-${_pad(ts.month)}-${_pad(ts.day)}.docx';

    return FillResult(
      fileName: outName,
      filledCount: 9,
      missing: const ['ИНН', 'Телефон'],
    );
  }

  String _pad(int n) => n.toString().padLeft(2, '0');
}
