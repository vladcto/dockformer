import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../ui/badges/app_badge.dart';
import 'field.dart';

part 'document.freezed.dart';

enum DocumentStatus { processing, success, warning, error, info, neutral }

extension DocumentStatusX on DocumentStatus {
  BadgeTone get tone {
    switch (this) {
      case DocumentStatus.success:
        return BadgeTone.success;
      case DocumentStatus.warning:
      case DocumentStatus.processing:
        return BadgeTone.warning;
      case DocumentStatus.error:
        return BadgeTone.error;
      case DocumentStatus.info:
        return BadgeTone.info;
      case DocumentStatus.neutral:
        return BadgeTone.neutral;
    }
  }
}

@freezed
class Document with _$Document {
  const factory Document({
    required String id,
    required String name,
    required DocumentStatus status,
    required List<DocField> fields,
    required DateTime createdAt,
    required int sizeBytes,
    @Default(false) bool hasFile,
  }) = _Document;
}
