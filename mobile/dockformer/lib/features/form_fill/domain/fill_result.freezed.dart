// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fill_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$FillResult {
  String get fileName => throw _privateConstructorUsedError;
  int get filledCount => throw _privateConstructorUsedError;
  List<String> get missing => throw _privateConstructorUsedError;
  String? get localPath => throw _privateConstructorUsedError;

  /// Create a copy of FillResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $FillResultCopyWith<FillResult> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FillResultCopyWith<$Res> {
  factory $FillResultCopyWith(
    FillResult value,
    $Res Function(FillResult) then,
  ) = _$FillResultCopyWithImpl<$Res, FillResult>;
  @useResult
  $Res call({
    String fileName,
    int filledCount,
    List<String> missing,
    String? localPath,
  });
}

/// @nodoc
class _$FillResultCopyWithImpl<$Res, $Val extends FillResult>
    implements $FillResultCopyWith<$Res> {
  _$FillResultCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of FillResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? fileName = null,
    Object? filledCount = null,
    Object? missing = null,
    Object? localPath = freezed,
  }) {
    return _then(
      _value.copyWith(
            fileName:
                null == fileName
                    ? _value.fileName
                    : fileName // ignore: cast_nullable_to_non_nullable
                        as String,
            filledCount:
                null == filledCount
                    ? _value.filledCount
                    : filledCount // ignore: cast_nullable_to_non_nullable
                        as int,
            missing:
                null == missing
                    ? _value.missing
                    : missing // ignore: cast_nullable_to_non_nullable
                        as List<String>,
            localPath:
                freezed == localPath
                    ? _value.localPath
                    : localPath // ignore: cast_nullable_to_non_nullable
                        as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$FillResultImplCopyWith<$Res>
    implements $FillResultCopyWith<$Res> {
  factory _$$FillResultImplCopyWith(
    _$FillResultImpl value,
    $Res Function(_$FillResultImpl) then,
  ) = __$$FillResultImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String fileName,
    int filledCount,
    List<String> missing,
    String? localPath,
  });
}

/// @nodoc
class __$$FillResultImplCopyWithImpl<$Res>
    extends _$FillResultCopyWithImpl<$Res, _$FillResultImpl>
    implements _$$FillResultImplCopyWith<$Res> {
  __$$FillResultImplCopyWithImpl(
    _$FillResultImpl _value,
    $Res Function(_$FillResultImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of FillResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? fileName = null,
    Object? filledCount = null,
    Object? missing = null,
    Object? localPath = freezed,
  }) {
    return _then(
      _$FillResultImpl(
        fileName:
            null == fileName
                ? _value.fileName
                : fileName // ignore: cast_nullable_to_non_nullable
                    as String,
        filledCount:
            null == filledCount
                ? _value.filledCount
                : filledCount // ignore: cast_nullable_to_non_nullable
                    as int,
        missing:
            null == missing
                ? _value._missing
                : missing // ignore: cast_nullable_to_non_nullable
                    as List<String>,
        localPath:
            freezed == localPath
                ? _value.localPath
                : localPath // ignore: cast_nullable_to_non_nullable
                    as String?,
      ),
    );
  }
}

/// @nodoc

class _$FillResultImpl implements _FillResult {
  const _$FillResultImpl({
    required this.fileName,
    required this.filledCount,
    required final List<String> missing,
    this.localPath,
  }) : _missing = missing;

  @override
  final String fileName;
  @override
  final int filledCount;
  final List<String> _missing;
  @override
  List<String> get missing {
    if (_missing is EqualUnmodifiableListView) return _missing;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_missing);
  }

  @override
  final String? localPath;

  @override
  String toString() {
    return 'FillResult(fileName: $fileName, filledCount: $filledCount, missing: $missing, localPath: $localPath)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FillResultImpl &&
            (identical(other.fileName, fileName) ||
                other.fileName == fileName) &&
            (identical(other.filledCount, filledCount) ||
                other.filledCount == filledCount) &&
            const DeepCollectionEquality().equals(other._missing, _missing) &&
            (identical(other.localPath, localPath) ||
                other.localPath == localPath));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    fileName,
    filledCount,
    const DeepCollectionEquality().hash(_missing),
    localPath,
  );

  /// Create a copy of FillResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FillResultImplCopyWith<_$FillResultImpl> get copyWith =>
      __$$FillResultImplCopyWithImpl<_$FillResultImpl>(this, _$identity);
}

abstract class _FillResult implements FillResult {
  const factory _FillResult({
    required final String fileName,
    required final int filledCount,
    required final List<String> missing,
    final String? localPath,
  }) = _$FillResultImpl;

  @override
  String get fileName;
  @override
  int get filledCount;
  @override
  List<String> get missing;
  @override
  String? get localPath;

  /// Create a copy of FillResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FillResultImplCopyWith<_$FillResultImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
