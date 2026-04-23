import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/documents_repository.dart';
import '../../domain/document.dart';

enum DocumentsFilter { all, success, processing, draft }

class DocumentsListState {
  final bool loading;
  final List<Document> items;
  final DocumentsFilter filter;
  final String? error;

  const DocumentsListState({
    this.loading = false,
    this.items = const [],
    this.filter = DocumentsFilter.all,
    this.error,
  });

  List<Document> get filtered {
    switch (filter) {
      case DocumentsFilter.all:
        return items;
      case DocumentsFilter.success:
        return items.where((d) => d.status == DocumentStatus.success).toList();
      case DocumentsFilter.processing:
        return items
            .where((d) =>
                d.status == DocumentStatus.processing ||
                d.status == DocumentStatus.warning ||
                d.status == DocumentStatus.info)
            .toList();
      case DocumentsFilter.draft:
        return items
            .where((d) =>
                d.status == DocumentStatus.neutral || d.status == DocumentStatus.error)
            .toList();
    }
  }

  DocumentsListState copyWith({
    bool? loading,
    List<Document>? items,
    DocumentsFilter? filter,
    Object? error = _sentinel,
  }) =>
      DocumentsListState(
        loading: loading ?? this.loading,
        items: items ?? this.items,
        filter: filter ?? this.filter,
        error: identical(error, _sentinel) ? this.error : error as String?,
      );
}

const _sentinel = Object();

class DocumentsListCubit extends Cubit<DocumentsListState> {
  final DocumentsRepository repo;
  StreamSubscription<List<Document>>? _sub;

  DocumentsListCubit(this.repo) : super(const DocumentsListState(loading: true)) {
    _sub = repo.watch().listen((items) {
      emit(state.copyWith(loading: false, items: items, error: null));
    }, onError: (e) {
      emit(state.copyWith(loading: false, error: 'Не удалось загрузить'));
    });
  }

  void setFilter(DocumentsFilter f) => emit(state.copyWith(filter: f));

  Future<void> refresh() async {
    emit(state.copyWith(loading: true));
    try {
      final items = await repo.list();
      emit(state.copyWith(loading: false, items: items, error: null));
    } catch (_) {
      emit(state.copyWith(loading: false, error: 'Не удалось загрузить'));
    }
  }

  Document? byId(String id) {
    for (final d in state.items) {
      if (d.id == id) return d;
    }
    return null;
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
