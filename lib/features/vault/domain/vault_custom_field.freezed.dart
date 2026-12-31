// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vault_custom_field.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VaultCustomField {

 String get id; String get label; String get value; VaultCustomFieldKind get kind;
/// Create a copy of VaultCustomField
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VaultCustomFieldCopyWith<VaultCustomField> get copyWith => _$VaultCustomFieldCopyWithImpl<VaultCustomField>(this as VaultCustomField, _$identity);

  /// Serializes this VaultCustomField to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VaultCustomField&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label)&&(identical(other.value, value) || other.value == value)&&(identical(other.kind, kind) || other.kind == kind));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,label,value,kind);

@override
String toString() {
  return 'VaultCustomField(id: $id, label: $label, value: $value, kind: $kind)';
}


}

/// @nodoc
abstract mixin class $VaultCustomFieldCopyWith<$Res>  {
  factory $VaultCustomFieldCopyWith(VaultCustomField value, $Res Function(VaultCustomField) _then) = _$VaultCustomFieldCopyWithImpl;
@useResult
$Res call({
 String id, String label, String value, VaultCustomFieldKind kind
});




}
/// @nodoc
class _$VaultCustomFieldCopyWithImpl<$Res>
    implements $VaultCustomFieldCopyWith<$Res> {
  _$VaultCustomFieldCopyWithImpl(this._self, this._then);

  final VaultCustomField _self;
  final $Res Function(VaultCustomField) _then;

/// Create a copy of VaultCustomField
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? label = null,Object? value = null,Object? kind = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as VaultCustomFieldKind,
  ));
}

}


/// Adds pattern-matching-related methods to [VaultCustomField].
extension VaultCustomFieldPatterns on VaultCustomField {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VaultCustomField value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VaultCustomField() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VaultCustomField value)  $default,){
final _that = this;
switch (_that) {
case _VaultCustomField():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VaultCustomField value)?  $default,){
final _that = this;
switch (_that) {
case _VaultCustomField() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String label,  String value,  VaultCustomFieldKind kind)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VaultCustomField() when $default != null:
return $default(_that.id,_that.label,_that.value,_that.kind);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String label,  String value,  VaultCustomFieldKind kind)  $default,) {final _that = this;
switch (_that) {
case _VaultCustomField():
return $default(_that.id,_that.label,_that.value,_that.kind);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String label,  String value,  VaultCustomFieldKind kind)?  $default,) {final _that = this;
switch (_that) {
case _VaultCustomField() when $default != null:
return $default(_that.id,_that.label,_that.value,_that.kind);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VaultCustomField implements VaultCustomField {
  const _VaultCustomField({required this.id, required this.label, required this.value, this.kind = VaultCustomFieldKind.text});
  factory _VaultCustomField.fromJson(Map<String, dynamic> json) => _$VaultCustomFieldFromJson(json);

@override final  String id;
@override final  String label;
@override final  String value;
@override@JsonKey() final  VaultCustomFieldKind kind;

/// Create a copy of VaultCustomField
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VaultCustomFieldCopyWith<_VaultCustomField> get copyWith => __$VaultCustomFieldCopyWithImpl<_VaultCustomField>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VaultCustomFieldToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VaultCustomField&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label)&&(identical(other.value, value) || other.value == value)&&(identical(other.kind, kind) || other.kind == kind));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,label,value,kind);

@override
String toString() {
  return 'VaultCustomField(id: $id, label: $label, value: $value, kind: $kind)';
}


}

/// @nodoc
abstract mixin class _$VaultCustomFieldCopyWith<$Res> implements $VaultCustomFieldCopyWith<$Res> {
  factory _$VaultCustomFieldCopyWith(_VaultCustomField value, $Res Function(_VaultCustomField) _then) = __$VaultCustomFieldCopyWithImpl;
@override @useResult
$Res call({
 String id, String label, String value, VaultCustomFieldKind kind
});




}
/// @nodoc
class __$VaultCustomFieldCopyWithImpl<$Res>
    implements _$VaultCustomFieldCopyWith<$Res> {
  __$VaultCustomFieldCopyWithImpl(this._self, this._then);

  final _VaultCustomField _self;
  final $Res Function(_VaultCustomField) _then;

/// Create a copy of VaultCustomField
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? label = null,Object? value = null,Object? kind = null,}) {
  return _then(_VaultCustomField(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as VaultCustomFieldKind,
  ));
}


}

// dart format on
