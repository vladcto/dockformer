// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'field.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$DocField {
  String get key => throw _privateConstructorUsedError;
  String get value => throw _privateConstructorUsedError;

  /// Create a copy of DocField
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DocFieldCopyWith<DocField> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DocFieldCopyWith<$Res> {
  factory $DocFieldCopyWith(DocField value, $Res Function(DocField) then) =
      _$DocFieldCopyWithImpl<$Res, DocField>;
  @useResult
  $Res call({String key, String value});
}

/// @nodoc
class _$DocFieldCopyWithImpl<$Res, $Val extends DocField>
    implements $DocFieldCopyWith<$Res> {
  _$DocFieldCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DocField
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? key = null, Object? value = null}) {
    return _then(
      _value.copyWith(
            key:
                null == key
                    ? _value.key
                    : key // ignore: cast_nullable_to_non_nullable
                        as String,
            value:
                null == value
                    ? _value.value
                    : value // ignore: cast_nullable_to_non_nullable
                        as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$DocFieldImplCopyWith<$Res>
    implements $DocFieldCopyWith<$Res> {
  factory _$$DocFieldImplCopyWith(
    _$DocFieldImpl value,
    $Res Function(_$DocFieldImpl) then,
  ) = __$$DocFieldImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String key, String value});
}

/// @nodoc
class __$$DocFieldImplCopyWithImpl<$Res>
    extends _$DocFieldCopyWithImpl<$Res, _$DocFieldImpl>
    implements _$$DocFieldImplCopyWith<$Res> {
  __$$DocFieldImplCopyWithImpl(
    _$DocFieldImpl _value,
    $Res Function(_$DocFieldImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of DocField
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? key = null, Object? value = null}) {
    return _then(
      _$DocFieldImpl(
        key:
            null == key
                ? _value.key
                : key // ignore: cast_nullable_to_non_nullable
                    as String,
        value:
            null == value
                ? _value.value
                : value // ignore: cast_nullable_to_non_nullable
                    as String,
      ),
    );
  }
}

/// @nodoc

class _$DocFieldImpl implements _DocField {
  const _$DocFieldImpl({required this.key, required this.value});

  @override
  final String key;
  @override
  final String value;

  @override
  String toString() {
    return 'DocField(key: $key, value: $value)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DocFieldImpl &&
            (identical(other.key, key) || other.key == key) &&
            (identical(other.value, value) || other.value == value));
  }

  @override
  int get hashCode => Object.hash(runtimeType, key, value);

  /// Create a copy of DocField
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DocFieldImplCopyWith<_$DocFieldImpl> get copyWith =>
      __$$DocFieldImplCopyWithImpl<_$DocFieldImpl>(this, _$identity);
}

abstract class _DocField implements DocField {
  const factory _DocField({
    required final String key,
    required final String value,
  }) = _$DocFieldImpl;

  @override
  String get key;
  @override
  String get value;

  /// Create a copy of DocField
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DocFieldImplCopyWith<_$DocFieldImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
