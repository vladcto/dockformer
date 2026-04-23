import '../domain/document.dart';
import '../domain/field.dart';

abstract class DocumentsRepository {
  Future<List<Document>> list();
  Future<Document> getById(String id);
  Future<Document> upload({required String fileName, required int sizeBytes, String? path});
  Future<Document> update({required String id, String? name, List<DocField>? fields});
  Future<void> delete(String id);
  Stream<List<Document>> watch();
}
