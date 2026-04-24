import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/form_repository.dart';
import '../../domain/fill_result.dart';

class FormTemplate {
  final String name;
  final int sizeBytes;
  final String? path;
  const FormTemplate({required this.name, required this.sizeBytes, this.path});
}

class FormFlowState {
  final FormTemplate? template;
  final Set<String> selectedDocumentIds;
  final bool submitting;
  final FillResult? result;
  final String? error;

  const FormFlowState({
    this.template,
    this.selectedDocumentIds = const {},
    this.submitting = false,
    this.result,
    this.error,
  });

  FormFlowState copyWith({
    FormTemplate? template,
    Set<String>? selectedDocumentIds,
    bool? submitting,
    FillResult? result,
    Object? error = _sentinel,
    bool clearTemplate = false,
    bool clearResult = false,
  }) =>
      FormFlowState(
        template: clearTemplate ? null : (template ?? this.template),
        selectedDocumentIds: selectedDocumentIds ?? this.selectedDocumentIds,
        submitting: submitting ?? this.submitting,
        result: clearResult ? null : (result ?? this.result),
        error: identical(error, _sentinel) ? this.error : error as String?,
      );
}

const _sentinel = Object();

class FormFlowCubit extends Cubit<FormFlowState> {
  final FormRepository repo;
  FormFlowCubit(this.repo) : super(const FormFlowState());

  void setTemplate(FormTemplate t) => emit(state.copyWith(template: t));
  void clearTemplate() => emit(state.copyWith(clearTemplate: true, selectedDocumentIds: {}));

  void toggleDocument(String id) {
    final next = Set<String>.from(state.selectedDocumentIds);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    emit(state.copyWith(selectedDocumentIds: next));
  }

  void selectAll(Iterable<String> ids) =>
      emit(state.copyWith(selectedDocumentIds: ids.toSet()));

  void deselectAll() => emit(state.copyWith(selectedDocumentIds: {}));

  Future<bool> submit() async {
    final t = state.template;
    if (t == null || state.selectedDocumentIds.isEmpty) return false;
    emit(state.copyWith(submitting: true, error: null));
    try {
      final res = await repo.fill(
        templateName: t.name,
        templateSizeBytes: t.sizeBytes,
        documentIds: state.selectedDocumentIds.toList(),
        templatePath: t.path,
      );
      emit(state.copyWith(submitting: false, result: res));
      return true;
    } catch (_) {
      emit(state.copyWith(submitting: false, error: 'Не удалось заполнить'));
      return false;
    }
  }

  void reset() => emit(const FormFlowState());
}
