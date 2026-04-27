import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/documents_repository.dart';
import '../../domain/document.dart';

sealed class UploadState {
  const UploadState();
}

class UploadProcessing extends UploadState {
  final double progress; // 0..1
  const UploadProcessing(this.progress);
}

class UploadDone extends UploadState {
  final Document document;
  const UploadDone(this.document);
}

class UploadFailed extends UploadState {
  final String message;
  const UploadFailed(this.message);
}

class UploadCubit extends Cubit<UploadState> {
  final DocumentsRepository repo;
  final String documentId;
  static const _timeoutDuration = Duration(minutes: 1);

  Timer? _poll;
  Timer? _progressTicker;
  Timer? _timeout;
  double _progress = 0.1;

  UploadCubit({required this.repo, required this.documentId})
      : super(const UploadProcessing(0.1)) {
    _start();
  }

  void _start() {
    _progressTicker = Timer.periodic(const Duration(milliseconds: 400), (_) {
      _progress = (_progress + 0.05).clamp(0.05, 0.9);
      if (state is UploadProcessing) emit(UploadProcessing(_progress));
    });
    _poll = Timer.periodic(const Duration(seconds: 1), (_) => _check());
    _timeout = Timer(_timeoutDuration, _onTimeout);
    _check();
  }

  Future<void> _check() async {
    try {
      final doc = await repo.getById(documentId);
      if (doc.status == DocumentStatus.processing) return;
      _stopTimers();
      if (doc.status == DocumentStatus.error) {
        emit(const UploadFailed(
            'Не удалось распознать документ. Похоже, файл некорректный.'));
      } else {
        emit(UploadDone(doc));
      }
    } catch (_) {
      // keep polling
    }
  }

  Future<void> _onTimeout() async {
    if (state is! UploadProcessing) return;
    _stopTimers();
    // Документ зависает в processing на бэке — скорее всего файл некорректный.
    // Удаляем его, чтобы не оставлять мусор.
    try {
      await repo.delete(documentId);
    } catch (_) {}
    emit(const UploadFailed(
        'Распознавание заняло больше минуты. Похоже, документ некорректный — попробуйте другой файл.'));
  }

  void _stopTimers() {
    _progressTicker?.cancel();
    _poll?.cancel();
    _timeout?.cancel();
    _progressTicker = null;
    _poll = null;
    _timeout = null;
  }

  Future<void> cancel() async {
    _stopTimers();
    try {
      await repo.delete(documentId);
    } catch (_) {}
  }

  @override
  Future<void> close() {
    _stopTimers();
    return super.close();
  }
}
