import 'package:freezed_annotation/freezed_annotation.dart';

part 'fill_result.freezed.dart';

@freezed
class FillResult with _$FillResult {
  const factory FillResult({
    required String fileName,
    required int filledCount,
    required List<String> missing,
    String? localPath,
  }) = _FillResult;
}
