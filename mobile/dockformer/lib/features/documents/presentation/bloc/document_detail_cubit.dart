import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/documents_repository.dart';
import '../../domain/document.dart';

class DocumentDetailState {
  final Document? document;
  final bool loading;
  final String? error;
  final bool deleting;

  const DocumentDetailState({
    this.document,
    this.loading = false,
    this.error,
    this.deleting = false,
  });

  DocumentDetailState copyWith({
    Document? document,
    bool? loading,
    Object? error = _sentinel,
    bool? deleting,
  }) =>
      DocumentDetailState(
        document: document ?? this.document,
        loading: loading ?? this.loading,
        error: identical(error, _sentinel) ? this.error : error as String?,
        deleting: deleting ?? this.deleting,
      );
}

const _sentinel = Object();

class DocumentDetailCubit extends Cubit<DocumentDetailState> {
  final DocumentsRepository repo;
  DocumentDetailCubit(this.repo) : super(const DocumentDetailState(loading: true));

  Future<void> load(String id) async {
    emit(state.copyWith(loading: true, error: null));
    try {
      final doc = await repo.getById(id);
      emit(state.copyWith(loading: false, document: doc));
    } catch (_) {
      emit(state.copyWith(loading: false, error: 'Не удалось загрузить'));
    }
  }

  Future<bool> delete() async {
    final doc = state.document;
    if (doc == null) return false;
    emit(state.copyWith(deleting: true));
    try {
      await repo.delete(doc.id);
      return true;
    } catch (_) {
      emit(state.copyWith(deleting: false, error: 'Не удалось удалить'));
      return false;
    }
  }
}
