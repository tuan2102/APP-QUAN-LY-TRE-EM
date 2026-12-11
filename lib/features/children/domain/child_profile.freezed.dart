// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'child_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChildProfile {

 String get id; String get name; DateTime get birthDate; Gender get gender; String? get photoUrl; String? get photoPath; String get ownerId; List<String> get parentIds;/// Vai trò của phụ huynh phụ `{uid: editor | viewer}`.
 Map<String, String> get parentRoles;/// Tên hiển thị của các phụ huynh `{uid: tên}`.
 Map<String, String> get parentNames;
/// Create a copy of ChildProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChildProfileCopyWith<ChildProfile> get copyWith => _$ChildProfileCopyWithImpl<ChildProfile>(this as ChildProfile, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChildProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChildProfile&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl)&&(identical(other.photoPath, _this.photoPath) || other.photoPath == _this.photoPath)&&(identical(other.ownerId, _this.ownerId) || other.ownerId == _this.ownerId)&&const DeepCollectionEquality().equals(other.parentIds, _this.parentIds)&&const DeepCollectionEquality().equals(other.parentRoles, _this.parentRoles)&&const DeepCollectionEquality().equals(other.parentNames, _this.parentNames));
}


@override
int get hashCode {
  final _this = this as ChildProfile;
  return Object.hash(runtimeType,_this.id,_this.name,_this.birthDate,_this.gender,_this.photoUrl,_this.photoPath,_this.ownerId,const DeepCollectionEquality().hash(_this.parentIds),const DeepCollectionEquality().hash(_this.parentRoles),const DeepCollectionEquality().hash(_this.parentNames));
}

@override
String toString() {
  final _this = this as ChildProfile;
  return 'ChildProfile(id: ${_this.id}, name: ${_this.name}, birthDate: ${_this.birthDate}, gender: ${_this.gender}, photoUrl: ${_this.photoUrl}, photoPath: ${_this.photoPath}, ownerId: ${_this.ownerId}, parentIds: ${_this.parentIds}, parentRoles: ${_this.parentRoles}, parentNames: ${_this.parentNames})';
}


}

/// @nodoc
abstract mixin class $ChildProfileCopyWith<$Res>  {
  factory $ChildProfileCopyWith(ChildProfile value, $Res Function(ChildProfile) _then) = _$ChildProfileCopyWithImpl;
@useResult
$Res call({
 String id, String name, DateTime birthDate, Gender gender, String? photoUrl, String? photoPath, String ownerId, List<String> parentIds, Map<String, String> parentRoles, Map<String, String> parentNames
});




}
/// @nodoc
class _$ChildProfileCopyWithImpl<$Res>
    implements $ChildProfileCopyWith<$Res> {
  _$ChildProfileCopyWithImpl(this._self, this._then);

  final ChildProfile _self;
  final $Res Function(ChildProfile) _then;

/// Create a copy of ChildProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? birthDate = null,Object? gender = null,Object? photoUrl = freezed,Object? photoPath = freezed,Object? ownerId = null,Object? parentIds = null,Object? parentRoles = null,Object? parentNames = null,}) {
  return _then(ChildProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,birthDate: null == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime,gender: null == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,photoPath: freezed == photoPath ? _self.photoPath : photoPath // ignore: cast_nullable_to_non_nullable
as String?,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,parentIds: null == parentIds ? _self.parentIds : parentIds // ignore: cast_nullable_to_non_nullable
as List<String>,parentRoles: null == parentRoles ? _self.parentRoles : parentRoles // ignore: cast_nullable_to_non_nullable
as Map<String, String>,parentNames: null == parentNames ? _self.parentNames : parentNames // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}

}


/// Adds pattern-matching-related methods to [ChildProfile].
extension ChildProfilePatterns on ChildProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChildProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChildProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChildProfile value)  $default,){
final _that = this;
switch (_that) {
case _ChildProfile():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChildProfile value)?  $default,){
final _that = this;
switch (_that) {
case _ChildProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  DateTime birthDate,  Gender gender,  String? photoUrl,  String? photoPath,  String ownerId,  List<String> parentIds,  Map<String, String> parentRoles,  Map<String, String> parentNames)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChildProfile() when $default != null:
return $default(_that.id,_that.name,_that.birthDate,_that.gender,_that.photoUrl,_that.photoPath,_that.ownerId,_that.parentIds,_that.parentRoles,_that.parentNames);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  DateTime birthDate,  Gender gender,  String? photoUrl,  String? photoPath,  String ownerId,  List<String> parentIds,  Map<String, String> parentRoles,  Map<String, String> parentNames)  $default,) {final _that = this;
switch (_that) {
case _ChildProfile():
return $default(_that.id,_that.name,_that.birthDate,_that.gender,_that.photoUrl,_that.photoPath,_that.ownerId,_that.parentIds,_that.parentRoles,_that.parentNames);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  DateTime birthDate,  Gender gender,  String? photoUrl,  String? photoPath,  String ownerId,  List<String> parentIds,  Map<String, String> parentRoles,  Map<String, String> parentNames)?  $default,) {final _that = this;
switch (_that) {
case _ChildProfile() when $default != null:
return $default(_that.id,_that.name,_that.birthDate,_that.gender,_that.photoUrl,_that.photoPath,_that.ownerId,_that.parentIds,_that.parentRoles,_that.parentNames);case _:
  return null;

}
}

}

/// @nodoc


class _ChildProfile extends ChildProfile {
  const _ChildProfile({required this.id, required this.name, required this.birthDate, required this.gender, this.photoUrl, this.photoPath, required this.ownerId,  List<String> parentIds = const <String>[],  Map<String, String> parentRoles = const <String, String>{},  Map<String, String> parentNames = const <String, String>{}}): _parentIds = parentIds,_parentRoles = parentRoles,_parentNames = parentNames,super._();
  

@override final  String id;
@override final  String name;
@override final  DateTime birthDate;
@override final  Gender gender;
@override final  String? photoUrl;
@override final  String? photoPath;
@override final  String ownerId;
 final  List<String> _parentIds;
@override@JsonKey() List<String> get parentIds {
  if (_parentIds is EqualUnmodifiableListView) return _parentIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_parentIds);
}

/// Vai trò của phụ huynh phụ `{uid: editor | viewer}`.
 final  Map<String, String> _parentRoles;
/// Vai trò của phụ huynh phụ `{uid: editor | viewer}`.
@override@JsonKey() Map<String, String> get parentRoles {
  if (_parentRoles is EqualUnmodifiableMapView) return _parentRoles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_parentRoles);
}

/// Tên hiển thị của các phụ huynh `{uid: tên}`.
 final  Map<String, String> _parentNames;
/// Tên hiển thị của các phụ huynh `{uid: tên}`.
@override@JsonKey() Map<String, String> get parentNames {
  if (_parentNames is EqualUnmodifiableMapView) return _parentNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_parentNames);
}


/// Create a copy of ChildProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChildProfileCopyWith<_ChildProfile> get copyWith => __$ChildProfileCopyWithImpl<_ChildProfile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChildProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.photoPath, photoPath) || other.photoPath == photoPath)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&const DeepCollectionEquality().equals(other.parentIds, _parentIds)&&const DeepCollectionEquality().equals(other.parentRoles, _parentRoles)&&const DeepCollectionEquality().equals(other.parentNames, _parentNames));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,birthDate,gender,photoUrl,photoPath,ownerId,const DeepCollectionEquality().hash(_parentIds),const DeepCollectionEquality().hash(_parentRoles),const DeepCollectionEquality().hash(_parentNames));
}

@override
String toString() {
    return 'ChildProfile(id: $id, name: $name, birthDate: $birthDate, gender: $gender, photoUrl: $photoUrl, photoPath: $photoPath, ownerId: $ownerId, parentIds: $parentIds, parentRoles: $parentRoles, parentNames: $parentNames)';
}


}

/// @nodoc
abstract mixin class _$ChildProfileCopyWith<$Res> implements $ChildProfileCopyWith<$Res> {
  factory _$ChildProfileCopyWith(_ChildProfile value, $Res Function(_ChildProfile) _then) = __$ChildProfileCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, DateTime birthDate, Gender gender, String? photoUrl, String? photoPath, String ownerId, List<String> parentIds, Map<String, String> parentRoles, Map<String, String> parentNames
});




}
/// @nodoc
class __$ChildProfileCopyWithImpl<$Res>
    implements _$ChildProfileCopyWith<$Res> {
  __$ChildProfileCopyWithImpl(this._self, this._then);

  final _ChildProfile _self;
  final $Res Function(_ChildProfile) _then;

/// Create a copy of ChildProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? birthDate = null,Object? gender = null,Object? photoUrl = freezed,Object? photoPath = freezed,Object? ownerId = null,Object? parentIds = null,Object? parentRoles = null,Object? parentNames = null,}) {
  return _then(_ChildProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,birthDate: null == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime,gender: null == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,photoPath: freezed == photoPath ? _self.photoPath : photoPath // ignore: cast_nullable_to_non_nullable
as String?,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,parentIds: null == parentIds ? _self._parentIds : parentIds // ignore: cast_nullable_to_non_nullable
as List<String>,parentRoles: null == parentRoles ? _self._parentRoles : parentRoles // ignore: cast_nullable_to_non_nullable
as Map<String, String>,parentNames: null == parentNames ? _self._parentNames : parentNames // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}


}

// dart format on
