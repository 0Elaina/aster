// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vault_password_history_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VaultPasswordHistoryEntry {

 String get id; String get itemId; String get password; DateTime get changedAt; String get source;
/// Create a copy of VaultPasswordHistoryEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VaultPasswordHistoryEntryCopyWith<VaultPasswordHistoryEntry> get copyWith => _$VaultPasswordHistoryEntryCopyWithImpl<VaultPasswordHistoryEntry>(this as VaultPasswordHistoryEntry, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VaultPasswordHistoryEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.password, password) || other.password == password)&&(identical(other.changedAt, changedAt) || other.changedAt == changedAt)&&(identical(other.source, source) || other.source == source));
}


@override
int get hashCode => Object.hash(runtimeType,id,itemId,password,changedAt,source);

@override
String toString() {
  return 'VaultPasswordHistoryEntry(id: $id, itemId: $itemId, password: $password, changedAt: $changedAt, source: $source)';
}


}

/// @nodoc
abstract mixin class $VaultPasswordHistoryEntryCopyWith<$Res>  {
  factory $VaultPasswordHistoryEntryCopyWith(VaultPasswordHistoryEntry value, $Res Function(VaultPasswordHistoryEntry) _then) = _$VaultPasswordHistoryEntryCopyWithImpl;
@useResult
$Res call({
 String id, String itemId, String password, DateTime changedAt, String source
});




}
/// @nodoc
class _$VaultPasswordHistoryEntryCopyWithImpl<$Res>
    implements $VaultPasswordHistoryEntryCopyWith<$Res> {
  _$VaultPasswordHistoryEntryCopyWithImpl(this._self, this._then);

  final VaultPasswordHistoryEntry _self;
  final $Res Function(VaultPasswordHistoryEntry) _then;

/// Create a copy of VaultPasswordHistoryEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? itemId = null,Object? password = null,Object? changedAt = null,Object? source = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,changedAt: null == changedAt ? _self.changedAt : changedAt // ignore: cast_nullable_to_non_nullable
as DateTime,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [VaultPasswordHistoryEntry].
extension VaultPasswordHistoryEntryPatterns on VaultPasswordHistoryEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VaultPasswordHistoryEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VaultPasswordHistoryEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VaultPasswordHistoryEntry value)  $default,){
final _that = this;
switch (_that) {
case _VaultPasswordHistoryEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VaultPasswordHistoryEntry value)?  $default,){
final _that = this;
switch (_that) {
case _VaultPasswordHistoryEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String itemId,  String password,  DateTime changedAt,  String source)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VaultPasswordHistoryEntry() when $default != null:
return $default(_that.id,_that.itemId,_that.password,_that.changedAt,_that.source);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String itemId,  String password,  DateTime changedAt,  String source)  $default,) {final _that = this;
switch (_that) {
case _VaultPasswordHistoryEntry():
return $default(_that.id,_that.itemId,_that.password,_that.changedAt,_that.source);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String itemId,  String password,  DateTime changedAt,  String source)?  $default,) {final _that = this;
switch (_that) {
case _VaultPasswordHistoryEntry() when $default != null:
return $default(_that.id,_that.itemId,_that.password,_that.changedAt,_that.source);case _:
  return null;

}
}

}

/// @nodoc


class _VaultPasswordHistoryEntry implements VaultPasswordHistoryEntry {
  const _VaultPasswordHistoryEntry({required this.id, required this.itemId, required this.password, required this.changedAt, required this.source});
  

@override final  String id;
@override final  String itemId;
@override final  String password;
@override final  DateTime changedAt;
@override final  String source;

/// Create a copy of VaultPasswordHistoryEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VaultPasswordHistoryEntryCopyWith<_VaultPasswordHistoryEntry> get copyWith => __$VaultPasswordHistoryEntryCopyWithImpl<_VaultPasswordHistoryEntry>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VaultPasswordHistoryEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.password, password) || other.password == password)&&(identical(other.changedAt, changedAt) || other.changedAt == changedAt)&&(identical(other.source, source) || other.source == source));
}


@override
int get hashCode => Object.hash(runtimeType,id,itemId,password,changedAt,source);

@override
String toString() {
  return 'VaultPasswordHistoryEntry(id: $id, itemId: $itemId, password: $password, changedAt: $changedAt, source: $source)';
}


}

/// @nodoc
abstract mixin class _$VaultPasswordHistoryEntryCopyWith<$Res> implements $VaultPasswordHistoryEntryCopyWith<$Res> {
  factory _$VaultPasswordHistoryEntryCopyWith(_VaultPasswordHistoryEntry value, $Res Function(_VaultPasswordHistoryEntry) _then) = __$VaultPasswordHistoryEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String itemId, String password, DateTime changedAt, String source
});




}
/// @nodoc
class __$VaultPasswordHistoryEntryCopyWithImpl<$Res>
    implements _$VaultPasswordHistoryEntryCopyWith<$Res> {
  __$VaultPasswordHistoryEntryCopyWithImpl(this._self, this._then);

  final _VaultPasswordHistoryEntry _self;
  final $Res Function(_VaultPasswordHistoryEntry) _then;

/// Create a copy of VaultPasswordHistoryEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? itemId = null,Object? password = null,Object? changedAt = null,Object? source = null,}) {
  return _then(_VaultPasswordHistoryEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,changedAt: null == changedAt ? _self.changedAt : changedAt // ignore: cast_nullable_to_non_nullable
as DateTime,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
