import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/documents_repository.dart';
import '../../domain/document.dart';
import '../../domain/field.dart';

class ResultFieldsState {
  final Document? document;
  final List<DocField> fields;
  final bool saving;
  final String? error;

  const ResultFieldsState({
    this.document,
    this.fields = const [],
    this.saving = false,
    this.error,
  });

  ResultFieldsState copyWith({
    Document? document,
    List<DocField>? fields,
    bool? saving,
    Object? error = _sentinel,
  }) =>
      ResultFieldsState(
        document: document ?? this.document,
        fields: fields ?? this.fields,
        saving: saving ?? this.saving,
        error: identical(error, _sentinel) ? this.error : error as String?,
      );
}

const _sentinel = Object();

class ResultFieldsCubit extends Cubit<ResultFieldsState> {
  final DocumentsRepository repo;

  ResultFieldsCubit(this.repo) : super(const ResultFieldsState());

  Future<void> load(String id) async {
    final doc = await repo.getById(id);
    emit(ResultFieldsState(document: doc, fields: List.of(doc.fields)));
  }

  void initWithDocument(Document doc) {
    emit(ResultFieldsState(document: doc, fields: List.of(doc.fields)));
  }

  void updateField(int index, DocField field) {
    final next = List.of(state.fields);
    next[index] = field;
    emit(state.copyWith(fields: next));
  }

  void addField(DocField field) {
    final next = List.of(state.fields)..add(field);
    emit(state.copyWith(fields: next));
  }

  void deleteField(int index) {
    final next = List.of(state.fields)..removeAt(index);
    emit(state.copyWith(fields: next));
  }

  Future<bool> save() async {
    final doc = state.document;
    if (doc == null) return false;
    emit(state.copyWith(saving: true, error: null));
    try {
      await repo.update(id: doc.id, fields: state.fields);
      emit(state.copyWith(saving: false));
      return true;
    } catch (_) {
      emit(state.copyWith(saving: false, error: 'Не удалось сохранить'));
      return false;
    }
  }
}
