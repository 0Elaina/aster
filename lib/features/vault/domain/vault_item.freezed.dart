// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vault_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VaultItem {

 String get id; String get itemType; String get title; String get username; String get password; List<String> get urls; String get notes; List<VaultCustomField> get customFields; List<VaultTag> get tags; bool get isFavorite; int get revision; String get contentHash; String get updatedByDeviceId; DateTime get createdAt; DateTime get updatedAt; DateTime? get trashedAt;
/// Create a copy of VaultItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VaultItemCopyWith<VaultItem> get copyWith => _$VaultItemCopyWithImpl<VaultItem>(this as VaultItem, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VaultItem&&(identical(other.id, id) || other.id == id)&&(identical(other.itemType, itemType) || other.itemType == itemType)&&(identical(other.title, title) || other.title == title)&&(identical(other.username, username) || other.username == username)&&(identical(other.password, password) || other.password == password)&&const DeepCollectionEquality().equals(other.urls, urls)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other.customFields, customFields)&&const DeepCollectionEquality().equals(other.tags, tags)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&(identical(other.revision, revision) || other.revision == revision)&&(identical(other.contentHash, contentHash) || other.contentHash == contentHash)&&(identical(other.updatedByDeviceId, updatedByDeviceId) || other.updatedByDeviceId == updatedByDeviceId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.trashedAt, trashedAt) || other.trashedAt == trashedAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,itemType,title,username,password,const DeepCollectionEquality().hash(urls),notes,const DeepCollectionEquality().hash(customFields),const DeepCollectionEquality().hash(tags),isFavorite,revision,contentHash,updatedByDeviceId,createdAt,updatedAt,trashedAt);

@override
String toString() {
  return 'VaultItem(id: $id, itemType: $itemType, title: $title, username: $username, password: $password, urls: $urls, notes: $notes, customFields: $customFields, tags: $tags, isFavorite: $isFavorite, revision: $revision, contentHash: $contentHash, updatedByDeviceId: $updatedByDeviceId, createdAt: $createdAt, updatedAt: $updatedAt, trashedAt: $trashedAt)';
}


}

/// @nodoc
abstract mixin class $VaultItemCopyWith<$Res>  {
  factory $VaultItemCopyWith(VaultItem value, $Res Function(VaultItem) _then) = _$VaultItemCopyWithImpl;
@useResult
$Res call({
 String id, String itemType, String title, String username, String password, List<String> urls, String notes, List<VaultCustomField> customFields, List<VaultTag> tags, bool isFavorite, int revision, String contentHash, String updatedByDeviceId, DateTime createdAt, DateTime updatedAt, DateTime? trashedAt
});




}
/// @nodoc
class _$VaultItemCopyWithImpl<$Res>
    implements $VaultItemCopyWith<$Res> {
  _$VaultItemCopyWithImpl(this._self, this._then);

  final VaultItem _self;
  final $Res Function(VaultItem) _then;

/// Create a copy of VaultItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? itemType = null,Object? title = null,Object? username = null,Object? password = null,Object? urls = null,Object? notes = null,Object? customFields = null,Object? tags = null,Object? isFavorite = null,Object? revision = null,Object? contentHash = null,Object? updatedByDeviceId = null,Object? createdAt = null,Object? updatedAt = null,Object? trashedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,itemType: null == itemType ? _self.itemType : itemType // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,urls: null == urls ? _self.urls : urls // ignore: cast_nullable_to_non_nullable
as List<String>,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,customFields: null == customFields ? _self.customFields : customFields // ignore: cast_nullable_to_non_nullable
as List<VaultCustomField>,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<VaultTag>,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,revision: null == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as int,contentHash: null == contentHash ? _self.contentHash : contentHash // ignore: cast_nullable_to_non_nullable
as String,updatedByDeviceId: null == updatedByDeviceId ? _self.updatedByDeviceId : updatedByDeviceId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,trashedAt: freezed == trashedAt ? _self.trashedAt : trashedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [VaultItem].
extension VaultItemPatterns on VaultItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VaultItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VaultItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VaultItem value)  $default,){
final _that = this;
switch (_that) {
case _VaultItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VaultItem value)?  $default,){
final _that = this;
switch (_that) {
case _VaultItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String itemType,  String title,  String username,  String password,  List<String> urls,  String notes,  List<VaultCustomField> customFields,  List<VaultTag> tags,  bool isFavorite,  int revision,  String contentHash,  String updatedByDeviceId,  DateTime createdAt,  DateTime updatedAt,  DateTime? trashedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VaultItem() when $default != null:
return $default(_that.id,_that.itemType,_that.title,_that.username,_that.password,_that.urls,_that.notes,_that.customFields,_that.tags,_that.isFavorite,_that.revision,_that.contentHash,_that.updatedByDeviceId,_that.createdAt,_that.updatedAt,_that.trashedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String itemType,  String title,  String username,  String password,  List<String> urls,  String notes,  List<VaultCustomField> customFields,  List<VaultTag> tags,  bool isFavorite,  int revision,  String contentHash,  String updatedByDeviceId,  DateTime createdAt,  DateTime updatedAt,  DateTime? trashedAt)  $default,) {final _that = this;
switch (_that) {
case _VaultItem():
return $default(_that.id,_that.itemType,_that.title,_that.username,_that.password,_that.urls,_that.notes,_that.customFields,_that.tags,_that.isFavorite,_that.revision,_that.contentHash,_that.updatedByDeviceId,_that.createdAt,_that.updatedAt,_that.trashedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String itemType,  String title,  String username,  String password,  List<String> urls,  String notes,  List<VaultCustomField> customFields,  List<VaultTag> tags,  bool isFavorite,  int revision,  String contentHash,  String updatedByDeviceId,  DateTime createdAt,  DateTime updatedAt,  DateTime? trashedAt)?  $default,) {final _that = this;
switch (_that) {
case _VaultItem() when $default != null:
return $default(_that.id,_that.itemType,_that.title,_that.username,_that.password,_that.urls,_that.notes,_that.customFields,_that.tags,_that.isFavorite,_that.revision,_that.contentHash,_that.updatedByDeviceId,_that.createdAt,_that.updatedAt,_that.trashedAt);case _:
  return null;

}
}

}

/// @nodoc


class _VaultItem extends VaultItem {
  const _VaultItem({required this.id, this.itemType = VaultItemTypes.login, required this.title, this.username = '', this.password = '', final  List<String> urls = const <String>[], this.notes = '', final  List<VaultCustomField> customFields = const <VaultCustomField>[], final  List<VaultTag> tags = const <VaultTag>[], this.isFavorite = false, this.revision = 1, required this.contentHash, required this.updatedByDeviceId, required this.createdAt, required this.updatedAt, this.trashedAt}): _urls = urls,_customFields = customFields,_tags = tags,super._();
  

@override final  String id;
@override@JsonKey() final  String itemType;
@override final  String title;
@override@JsonKey() final  String username;
@override@JsonKey() final  String password;
 final  List<String> _urls;
@override@JsonKey() List<String> get urls {
  if (_urls is EqualUnmodifiableListView) return _urls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_urls);
}

@override@JsonKey() final  String notes;
 final  List<VaultCustomField> _customFields;
@override@JsonKey() List<VaultCustomField> get customFields {
  if (_customFields is EqualUnmodifiableListView) return _customFields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_customFields);
}

 final  List<VaultTag> _tags;
@override@JsonKey() List<VaultTag> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey() final  bool isFavorite;
@override@JsonKey() final  int revision;
@override final  String contentHash;
@override final  String updatedByDeviceId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  DateTime? trashedAt;

/// Create a copy of VaultItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VaultItemCopyWith<_VaultItem> get copyWith => __$VaultItemCopyWithImpl<_VaultItem>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VaultItem&&(identical(other.id, id) || other.id == id)&&(identical(other.itemType, itemType) || other.itemType == itemType)&&(identical(other.title, title) || other.title == title)&&(identical(other.username, username) || other.username == username)&&(identical(other.password, password) || other.password == password)&&const DeepCollectionEquality().equals(other._urls, _urls)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other._customFields, _customFields)&&const DeepCollectionEquality().equals(other._tags, _tags)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&(identical(other.revision, revision) || other.revision == revision)&&(identical(other.contentHash, contentHash) || other.contentHash == contentHash)&&(identical(other.updatedByDeviceId, updatedByDeviceId) || other.updatedByDeviceId == updatedByDeviceId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.trashedAt, trashedAt) || other.trashedAt == trashedAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,itemType,title,username,password,const DeepCollectionEquality().hash(_urls),notes,const DeepCollectionEquality().hash(_customFields),const DeepCollectionEquality().hash(_tags),isFavorite,revision,contentHash,updatedByDeviceId,createdAt,updatedAt,trashedAt);

@override
String toString() {
  return 'VaultItem(id: $id, itemType: $itemType, title: $title, username: $username, password: $password, urls: $urls, notes: $notes, customFields: $customFields, tags: $tags, isFavorite: $isFavorite, revision: $revision, contentHash: $contentHash, updatedByDeviceId: $updatedByDeviceId, createdAt: $createdAt, updatedAt: $updatedAt, trashedAt: $trashedAt)';
}


}

/// @nodoc
abstract mixin class _$VaultItemCopyWith<$Res> implements $VaultItemCopyWith<$Res> {
  factory _$VaultItemCopyWith(_VaultItem value, $Res Function(_VaultItem) _then) = __$VaultItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String itemType, String title, String username, String password, List<String> urls, String notes, List<VaultCustomField> customFields, List<VaultTag> tags, bool isFavorite, int revision, String contentHash, String updatedByDeviceId, DateTime createdAt, DateTime updatedAt, DateTime? trashedAt
});




}
/// @nodoc
class __$VaultItemCopyWithImpl<$Res>
    implements _$VaultItemCopyWith<$Res> {
  __$VaultItemCopyWithImpl(this._self, this._then);

  final _VaultItem _self;
  final $Res Function(_VaultItem) _then;

/// Create a copy of VaultItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? itemType = null,Object? title = null,Object? username = null,Object? password = null,Object? urls = null,Object? notes = null,Object? customFields = null,Object? tags = null,Object? isFavorite = null,Object? revision = null,Object? contentHash = null,Object? updatedByDeviceId = null,Object? createdAt = null,Object? updatedAt = null,Object? trashedAt = freezed,}) {
  return _then(_VaultItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,itemType: null == itemType ? _self.itemType : itemType // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,urls: null == urls ? _self._urls : urls // ignore: cast_nullable_to_non_nullable
as List<String>,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,customFields: null == customFields ? _self._customFields : customFields // ignore: cast_nullable_to_non_nullable
as List<VaultCustomField>,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<VaultTag>,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,revision: null == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as int,contentHash: null == contentHash ? _self.contentHash : contentHash // ignore: cast_nullable_to_non_nullable
as String,updatedByDeviceId: null == updatedByDeviceId ? _self.updatedByDeviceId : updatedByDeviceId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,trashedAt: freezed == trashedAt ? _self.trashedAt : trashedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$VaultItemDraft {

 String get itemType; String get title; String get username; String get password; List<String> get urls; String get notes; List<VaultCustomField> get customFields; List<String> get tagIds; bool get isFavorite;
/// Create a copy of VaultItemDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VaultItemDraftCopyWith<VaultItemDraft> get copyWith => _$VaultItemDraftCopyWithImpl<VaultItemDraft>(this as VaultItemDraft, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VaultItemDraft&&(identical(other.itemType, itemType) || other.itemType == itemType)&&(identical(other.title, title) || other.title == title)&&(identical(other.username, username) || other.username == username)&&(identical(other.password, password) || other.password == password)&&const DeepCollectionEquality().equals(other.urls, urls)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other.customFields, customFields)&&const DeepCollectionEquality().equals(other.tagIds, tagIds)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite));
}


@override
int get hashCode => Object.hash(runtimeType,itemType,title,username,password,const DeepCollectionEquality().hash(urls),notes,const DeepCollectionEquality().hash(customFields),const DeepCollectionEquality().hash(tagIds),isFavorite);

@override
String toString() {
  return 'VaultItemDraft(itemType: $itemType, title: $title, username: $username, password: $password, urls: $urls, notes: $notes, customFields: $customFields, tagIds: $tagIds, isFavorite: $isFavorite)';
}


}

/// @nodoc
abstract mixin class $VaultItemDraftCopyWith<$Res>  {
  factory $VaultItemDraftCopyWith(VaultItemDraft value, $Res Function(VaultItemDraft) _then) = _$VaultItemDraftCopyWithImpl;
@useResult
$Res call({
 String itemType, String title, String username, String password, List<String> urls, String notes, List<VaultCustomField> customFields, List<String> tagIds, bool isFavorite
});




}
/// @nodoc
class _$VaultItemDraftCopyWithImpl<$Res>
    implements $VaultItemDraftCopyWith<$Res> {
  _$VaultItemDraftCopyWithImpl(this._self, this._then);

  final VaultItemDraft _self;
  final $Res Function(VaultItemDraft) _then;

/// Create a copy of VaultItemDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? itemType = null,Object? title = null,Object? username = null,Object? password = null,Object? urls = null,Object? notes = null,Object? customFields = null,Object? tagIds = null,Object? isFavorite = null,}) {
  return _then(_self.copyWith(
itemType: null == itemType ? _self.itemType : itemType // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,urls: null == urls ? _self.urls : urls // ignore: cast_nullable_to_non_nullable
as List<String>,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,customFields: null == customFields ? _self.customFields : customFields // ignore: cast_nullable_to_non_nullable
as List<VaultCustomField>,tagIds: null == tagIds ? _self.tagIds : tagIds // ignore: cast_nullable_to_non_nullable
as List<String>,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [VaultItemDraft].
extension VaultItemDraftPatterns on VaultItemDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VaultItemDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VaultItemDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VaultItemDraft value)  $default,){
final _that = this;
switch (_that) {
case _VaultItemDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VaultItemDraft value)?  $default,){
final _that = this;
switch (_that) {
case _VaultItemDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String itemType,  String title,  String username,  String password,  List<String> urls,  String notes,  List<VaultCustomField> customFields,  List<String> tagIds,  bool isFavorite)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VaultItemDraft() when $default != null:
return $default(_that.itemType,_that.title,_that.username,_that.password,_that.urls,_that.notes,_that.customFields,_that.tagIds,_that.isFavorite);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String itemType,  String title,  String username,  String password,  List<String> urls,  String notes,  List<VaultCustomField> customFields,  List<String> tagIds,  bool isFavorite)  $default,) {final _that = this;
switch (_that) {
case _VaultItemDraft():
return $default(_that.itemType,_that.title,_that.username,_that.password,_that.urls,_that.notes,_that.customFields,_that.tagIds,_that.isFavorite);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String itemType,  String title,  String username,  String password,  List<String> urls,  String notes,  List<VaultCustomField> customFields,  List<String> tagIds,  bool isFavorite)?  $default,) {final _that = this;
switch (_that) {
case _VaultItemDraft() when $default != null:
return $default(_that.itemType,_that.title,_that.username,_that.password,_that.urls,_that.notes,_that.customFields,_that.tagIds,_that.isFavorite);case _:
  return null;

}
}

}

/// @nodoc


class _VaultItemDraft implements VaultItemDraft {
  const _VaultItemDraft({this.itemType = VaultItemTypes.login, required this.title, this.username = '', this.password = '', final  List<String> urls = const <String>[], this.notes = '', final  List<VaultCustomField> customFields = const <VaultCustomField>[], final  List<String> tagIds = const <String>[], this.isFavorite = false}): _urls = urls,_customFields = customFields,_tagIds = tagIds;
  

@override@JsonKey() final  String itemType;
@override final  String title;
@override@JsonKey() final  String username;
@override@JsonKey() final  String password;
 final  List<String> _urls;
@override@JsonKey() List<String> get urls {
  if (_urls is EqualUnmodifiableListView) return _urls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_urls);
}

@override@JsonKey() final  String notes;
 final  List<VaultCustomField> _customFields;
@override@JsonKey() List<VaultCustomField> get customFields {
  if (_customFields is EqualUnmodifiableListView) return _customFields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_customFields);
}

 final  List<String> _tagIds;
@override@JsonKey() List<String> get tagIds {
  if (_tagIds is EqualUnmodifiableListView) return _tagIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tagIds);
}

@override@JsonKey() final  bool isFavorite;

/// Create a copy of VaultItemDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VaultItemDraftCopyWith<_VaultItemDraft> get copyWith => __$VaultItemDraftCopyWithImpl<_VaultItemDraft>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VaultItemDraft&&(identical(other.itemType, itemType) || other.itemType == itemType)&&(identical(other.title, title) || other.title == title)&&(identical(other.username, username) || other.username == username)&&(identical(other.password, password) || other.password == password)&&const DeepCollectionEquality().equals(other._urls, _urls)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other._customFields, _customFields)&&const DeepCollectionEquality().equals(other._tagIds, _tagIds)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite));
}


@override
int get hashCode => Object.hash(runtimeType,itemType,title,username,password,const DeepCollectionEquality().hash(_urls),notes,const DeepCollectionEquality().hash(_customFields),const DeepCollectionEquality().hash(_tagIds),isFavorite);

@override
String toString() {
  return 'VaultItemDraft(itemType: $itemType, title: $title, username: $username, password: $password, urls: $urls, notes: $notes, customFields: $customFields, tagIds: $tagIds, isFavorite: $isFavorite)';
}


}

/// @nodoc
abstract mixin class _$VaultItemDraftCopyWith<$Res> implements $VaultItemDraftCopyWith<$Res> {
  factory _$VaultItemDraftCopyWith(_VaultItemDraft value, $Res Function(_VaultItemDraft) _then) = __$VaultItemDraftCopyWithImpl;
@override @useResult
$Res call({
 String itemType, String title, String username, String password, List<String> urls, String notes, List<VaultCustomField> customFields, List<String> tagIds, bool isFavorite
});




}
/// @nodoc
class __$VaultItemDraftCopyWithImpl<$Res>
    implements _$VaultItemDraftCopyWith<$Res> {
  __$VaultItemDraftCopyWithImpl(this._self, this._then);

  final _VaultItemDraft _self;
  final $Res Function(_VaultItemDraft) _then;

/// Create a copy of VaultItemDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? itemType = null,Object? title = null,Object? username = null,Object? password = null,Object? urls = null,Object? notes = null,Object? customFields = null,Object? tagIds = null,Object? isFavorite = null,}) {
  return _then(_VaultItemDraft(
itemType: null == itemType ? _self.itemType : itemType // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,urls: null == urls ? _self._urls : urls // ignore: cast_nullable_to_non_nullable
as List<String>,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,customFields: null == customFields ? _self._customFields : customFields // ignore: cast_nullable_to_non_nullable
as List<VaultCustomField>,tagIds: null == tagIds ? _self._tagIds : tagIds // ignore: cast_nullable_to_non_nullable
as List<String>,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$VaultFilter {

 VaultSection get section; String? get tagId; String get query;
/// Create a copy of VaultFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VaultFilterCopyWith<VaultFilter> get copyWith => _$VaultFilterCopyWithImpl<VaultFilter>(this as VaultFilter, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VaultFilter&&(identical(other.section, section) || other.section == section)&&(identical(other.tagId, tagId) || other.tagId == tagId)&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode => Object.hash(runtimeType,section,tagId,query);

@override
String toString() {
  return 'VaultFilter(section: $section, tagId: $tagId, query: $query)';
}


}

/// @nodoc
abstract mixin class $VaultFilterCopyWith<$Res>  {
  factory $VaultFilterCopyWith(VaultFilter value, $Res Function(VaultFilter) _then) = _$VaultFilterCopyWithImpl;
@useResult
$Res call({
 VaultSection section, String? tagId, String query
});




}
/// @nodoc
class _$VaultFilterCopyWithImpl<$Res>
    implements $VaultFilterCopyWith<$Res> {
  _$VaultFilterCopyWithImpl(this._self, this._then);

  final VaultFilter _self;
  final $Res Function(VaultFilter) _then;

/// Create a copy of VaultFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? section = null,Object? tagId = freezed,Object? query = null,}) {
  return _then(_self.copyWith(
section: null == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as VaultSection,tagId: freezed == tagId ? _self.tagId : tagId // ignore: cast_nullable_to_non_nullable
as String?,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [VaultFilter].
extension VaultFilterPatterns on VaultFilter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VaultFilter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VaultFilter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VaultFilter value)  $default,){
final _that = this;
switch (_that) {
case _VaultFilter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VaultFilter value)?  $default,){
final _that = this;
switch (_that) {
case _VaultFilter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( VaultSection section,  String? tagId,  String query)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VaultFilter() when $default != null:
return $default(_that.section,_that.tagId,_that.query);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( VaultSection section,  String? tagId,  String query)  $default,) {final _that = this;
switch (_that) {
case _VaultFilter():
return $default(_that.section,_that.tagId,_that.query);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( VaultSection section,  String? tagId,  String query)?  $default,) {final _that = this;
switch (_that) {
case _VaultFilter() when $default != null:
return $default(_that.section,_that.tagId,_that.query);case _:
  return null;

}
}

}

/// @nodoc


class _VaultFilter implements VaultFilter {
  const _VaultFilter({this.section = VaultSection.all, this.tagId, this.query = ''});
  

@override@JsonKey() final  VaultSection section;
@override final  String? tagId;
@override@JsonKey() final  String query;

/// Create a copy of VaultFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VaultFilterCopyWith<_VaultFilter> get copyWith => __$VaultFilterCopyWithImpl<_VaultFilter>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VaultFilter&&(identical(other.section, section) || other.section == section)&&(identical(other.tagId, tagId) || other.tagId == tagId)&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode => Object.hash(runtimeType,section,tagId,query);

@override
String toString() {
  return 'VaultFilter(section: $section, tagId: $tagId, query: $query)';
}


}

/// @nodoc
abstract mixin class _$VaultFilterCopyWith<$Res> implements $VaultFilterCopyWith<$Res> {
  factory _$VaultFilterCopyWith(_VaultFilter value, $Res Function(_VaultFilter) _then) = __$VaultFilterCopyWithImpl;
@override @useResult
$Res call({
 VaultSection section, String? tagId, String query
});




}
/// @nodoc
class __$VaultFilterCopyWithImpl<$Res>
    implements _$VaultFilterCopyWith<$Res> {
  __$VaultFilterCopyWithImpl(this._self, this._then);

  final _VaultFilter _self;
  final $Res Function(_VaultFilter) _then;

/// Create a copy of VaultFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? section = null,Object? tagId = freezed,Object? query = null,}) {
  return _then(_VaultFilter(
section: null == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as VaultSection,tagId: freezed == tagId ? _self.tagId : tagId // ignore: cast_nullable_to_non_nullable
as String?,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
