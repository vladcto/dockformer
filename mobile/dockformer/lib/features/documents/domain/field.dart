import 'package:freezed_annotation/freezed_annotation.dart';

part 'field.freezed.dart';

@freezed
class DocField with _$DocField {
  const factory DocField({
    required String key,
    required String value,
  }) = _DocField;
}
