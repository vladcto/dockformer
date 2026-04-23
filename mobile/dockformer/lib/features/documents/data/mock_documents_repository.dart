import 'dart:async';

import '../domain/document.dart';
import '../domain/field.dart';
import 'documents_repository.dart';

class MockDocumentsRepository implements DocumentsRepository {
  final _controller = StreamController<List<Document>>.broadcast();
  final List<Document> _items = [];

  MockDocumentsRepository() {
    _seed();
  }

  void _seed() {
    final now = DateTime.now();
    _items.addAll([
      Document(
        id: 'd1',
        name: 'Паспорт РФ.pdf',
        status: DocumentStatus.success,
        fields: const [
          DocField(key: 'ФИО', value: 'Иванов Иван Иванович'),
          DocField(key: 'Дата рождения', value: '12.05.1990'),
          DocField(key: 'Серия', value: '4509'),
          DocField(key: 'Номер', value: '123456'),
          DocField(key: 'Кем выдан', value: 'ОУФМС России'),
          DocField(key: 'Дата выдачи', value: '01.06.2015'),
        ],
        createdAt: now.subtract(const Duration(hours: 2)),
        sizeBytes: 2_400_000,
      ),
      Document(
        id: 'd2',
        name: 'СНИЛС.pdf',
        status: DocumentStatus.success,
        fields: const [
          DocField(key: 'Номер', value: '123-456-789 00'),
          DocField(key: 'ФИО', value: 'Иванов Иван Иванович'),
          DocField(key: 'Дата рождения', value: '12.05.1990'),
        ],
        createdAt: now.subtract(const Duration(days: 1)),
        sizeBytes: 540_000,
      ),
      Document(
        id: 'd3',
        name: 'ИНН.jpg',
        status: DocumentStatus.processing,
        fields: const [],
        createdAt: now.subtract(const Duration(days: 2)),
        sizeBytes: 1_100_000,
      ),
    ]);
  }

  void _emit() => _controller.add(List.unmodifiable(_items));

  @override
  Stream<List<Document>> watch() {
    Future<void>.microtask(_emit);
    return _controller.stream;
  }

  @override
  Future<List<Document>> list() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return List.unmodifiable(_items);
  }

  @override
  Future<Document> getById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return _items.firstWhere((d) => d.id == id);
  }

  @override
  Future<Document> upload({required String fileName, required int sizeBytes, String? path}) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final id = 'd${DateTime.now().millisecondsSinceEpoch}';
    final doc = Document(
      id: id,
      name: fileName,
      status: DocumentStatus.processing,
      fields: const [],
      createdAt: DateTime.now(),
      sizeBytes: sizeBytes,
    );
    _items.insert(0, doc);
    _emit();
    Timer(const Duration(seconds: 4), () {
      final idx = _items.indexWhere((d) => d.id == id);
      if (idx == -1) return;
      _items[idx] = _items[idx].copyWith(
        status: DocumentStatus.success,
        fields: _generatedFields(),
      );
      _emit();
    });
    return doc;
  }

  List<DocField> _generatedFields() {
    return const [
      DocField(key: 'ФИО', value: 'Иванов Иван Иванович'),
      DocField(key: 'Дата рождения', value: '12.05.1990'),
      DocField(key: 'Адрес', value: 'г. Москва, ул. Ленина, д. 1'),
      DocField(key: 'ИНН', value: '770123456789'),
      DocField(key: 'Телефон', value: '+7 999 123-45-67'),
      DocField(key: 'Email', value: 'ivanov@example.com'),
    ];
  }

  @override
  Future<Document> update({required String id, String? name, List<DocField>? fields}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final idx = _items.indexWhere((d) => d.id == id);
    if (idx == -1) throw StateError('Not found');
    final updated = _items[idx].copyWith(
      name: name ?? _items[idx].name,
      fields: fields ?? _items[idx].fields,
    );
    _items[idx] = updated;
    _emit();
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _items.removeWhere((d) => d.id == id);
    _emit();
  }
}
