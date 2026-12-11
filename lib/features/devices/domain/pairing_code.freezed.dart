// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pairing_code.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LinkedChild {

 String get childId; String get childName; String get deviceId;
/// Create a copy of LinkedChild
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinkedChildCopyWith<LinkedChild> get copyWith => _$LinkedChildCopyWithImpl<LinkedChild>(this as LinkedChild, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LinkedChild;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LinkedChild&&(identical(other.childId, _this.childId) || other.childId == _this.childId)&&(identical(other.childName, _this.childName) || other.childName == _this.childName)&&(identical(other.deviceId, _this.deviceId) || other.deviceId == _this.deviceId));
}


@override
int get hashCode {
  final _this = this as LinkedChild;
  return Object.hash(runtimeType,_this.childId,_this.childName,_this.deviceId);
}

@override
String toString() {
  final _this = this as LinkedChild;
  return 'LinkedChild(childId: ${_this.childId}, childName: ${_this.childName}, deviceId: ${_this.deviceId})';
}


}

/// @nodoc
abstract mixin class $LinkedChildCopyWith<$Res>  {
  factory $LinkedChildCopyWith(LinkedChild value, $Res Function(LinkedChild) _then) = _$LinkedChildCopyWithImpl;
@useResult
$Res call({
 String childId, String childName, String deviceId
});




}
/// @nodoc
class _$LinkedChildCopyWithImpl<$Res>
    implements $LinkedChildCopyWith<$Res> {
  _$LinkedChildCopyWithImpl(this._self, this._then);

  final LinkedChild _self;
  final $Res Function(LinkedChild) _then;

/// Create a copy of LinkedChild
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? childId = null,Object? childName = null,Object? deviceId = null,}) {
  return _then(LinkedChild(
childId: null == childId ? _self.childId : childId // ignore: cast_nullable_to_non_nullable
as String,childName: null == childName ? _self.childName : childName // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LinkedChild].
extension LinkedChildPatterns on LinkedChild {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LinkedChild value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LinkedChild() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LinkedChild value)  $default,){
final _that = this;
switch (_that) {
case _LinkedChild():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LinkedChild value)?  $default,){
final _that = this;
switch (_that) {
case _LinkedChild() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String childId,  String childName,  String deviceId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LinkedChild() when $default != null:
return $default(_that.childId,_that.childName,_that.deviceId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String childId,  String childName,  String deviceId)  $default,) {final _that = this;
switch (_that) {
case _LinkedChild():
return $default(_that.childId,_that.childName,_that.deviceId);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String childId,  String childName,  String deviceId)?  $default,) {final _that = this;
switch (_that) {
case _LinkedChild() when $default != null:
return $default(_that.childId,_that.childName,_that.deviceId);case _:
  return null;

}
}

}

/// @nodoc


class _LinkedChild implements LinkedChild {
  const _LinkedChild({required this.childId, required this.childName, required this.deviceId});
  

@override final  String childId;
@override final  String childName;
@override final  String deviceId;

/// Create a copy of LinkedChild
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LinkedChildCopyWith<_LinkedChild> get copyWith => __$LinkedChildCopyWithImpl<_LinkedChild>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LinkedChild&&(identical(other.childId, childId) || other.childId == childId)&&(identical(other.childName, childName) || other.childName == childName)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,childId,childName,deviceId);
}

@override
String toString() {
    return 'LinkedChild(childId: $childId, childName: $childName, deviceId: $deviceId)';
}


}

/// @nodoc
abstract mixin class _$LinkedChildCopyWith<$Res> implements $LinkedChildCopyWith<$Res> {
  factory _$LinkedChildCopyWith(_LinkedChild value, $Res Function(_LinkedChild) _then) = __$LinkedChildCopyWithImpl;
@override @useResult
$Res call({
 String childId, String childName, String deviceId
});




}
/// @nodoc
class __$LinkedChildCopyWithImpl<$Res>
    implements _$LinkedChildCopyWith<$Res> {
  __$LinkedChildCopyWithImpl(this._self, this._then);

  final _LinkedChild _self;
  final $Res Function(_LinkedChild) _then;

/// Create a copy of LinkedChild
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? childId = null,Object? childName = null,Object? deviceId = null,}) {
  return _then(_LinkedChild(
childId: null == childId ? _self.childId : childId // ignore: cast_nullable_to_non_nullable
as String,childName: null == childName ? _self.childName : childName // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ChildDevice {

 String get id; String get name; String get manufacturer; String get model; String get androidVersion; int get sdkInt; int? get batteryPercent; DateTime? get lastOnlineAt; DateTime? get linkedAt;
/// Create a copy of ChildDevice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChildDeviceCopyWith<ChildDevice> get copyWith => _$ChildDeviceCopyWithImpl<ChildDevice>(this as ChildDevice, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChildDevice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChildDevice&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.manufacturer, _this.manufacturer) || other.manufacturer == _this.manufacturer)&&(identical(other.model, _this.model) || other.model == _this.model)&&(identical(other.androidVersion, _this.androidVersion) || other.androidVersion == _this.androidVersion)&&(identical(other.sdkInt, _this.sdkInt) || other.sdkInt == _this.sdkInt)&&(identical(other.batteryPercent, _this.batteryPercent) || other.batteryPercent == _this.batteryPercent)&&(identical(other.lastOnlineAt, _this.lastOnlineAt) || other.lastOnlineAt == _this.lastOnlineAt)&&(identical(other.linkedAt, _this.linkedAt) || other.linkedAt == _this.linkedAt));
}


@override
int get hashCode {
  final _this = this as ChildDevice;
  return Object.hash(runtimeType,_this.id,_this.name,_this.manufacturer,_this.model,_this.androidVersion,_this.sdkInt,_this.batteryPercent,_this.lastOnlineAt,_this.linkedAt);
}

@override
String toString() {
  final _this = this as ChildDevice;
  return 'ChildDevice(id: ${_this.id}, name: ${_this.name}, manufacturer: ${_this.manufacturer}, model: ${_this.model}, androidVersion: ${_this.androidVersion}, sdkInt: ${_this.sdkInt}, batteryPercent: ${_this.batteryPercent}, lastOnlineAt: ${_this.lastOnlineAt}, linkedAt: ${_this.linkedAt})';
}


}

/// @nodoc
abstract mixin class $ChildDeviceCopyWith<$Res>  {
  factory $ChildDeviceCopyWith(ChildDevice value, $Res Function(ChildDevice) _then) = _$ChildDeviceCopyWithImpl;
@useResult
$Res call({
 String id, String name, String manufacturer, String model, String androidVersion, int sdkInt, int? batteryPercent, DateTime? lastOnlineAt, DateTime? linkedAt
});




}
/// @nodoc
class _$ChildDeviceCopyWithImpl<$Res>
    implements $ChildDeviceCopyWith<$Res> {
  _$ChildDeviceCopyWithImpl(this._self, this._then);

  final ChildDevice _self;
  final $Res Function(ChildDevice) _then;

/// Create a copy of ChildDevice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? manufacturer = null,Object? model = null,Object? androidVersion = null,Object? sdkInt = null,Object? batteryPercent = freezed,Object? lastOnlineAt = freezed,Object? linkedAt = freezed,}) {
  return _then(ChildDevice(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,manufacturer: null == manufacturer ? _self.manufacturer : manufacturer // ignore: cast_nullable_to_non_nullable
as String,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,androidVersion: null == androidVersion ? _self.androidVersion : androidVersion // ignore: cast_nullable_to_non_nullable
as String,sdkInt: null == sdkInt ? _self.sdkInt : sdkInt // ignore: cast_nullable_to_non_nullable
as int,batteryPercent: freezed == batteryPercent ? _self.batteryPercent : batteryPercent // ignore: cast_nullable_to_non_nullable
as int?,lastOnlineAt: freezed == lastOnlineAt ? _self.lastOnlineAt : lastOnlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,linkedAt: freezed == linkedAt ? _self.linkedAt : linkedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChildDevice].
extension ChildDevicePatterns on ChildDevice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChildDevice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChildDevice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChildDevice value)  $default,){
final _that = this;
switch (_that) {
case _ChildDevice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChildDevice value)?  $default,){
final _that = this;
switch (_that) {
case _ChildDevice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String manufacturer,  String model,  String androidVersion,  int sdkInt,  int? batteryPercent,  DateTime? lastOnlineAt,  DateTime? linkedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChildDevice() when $default != null:
return $default(_that.id,_that.name,_that.manufacturer,_that.model,_that.androidVersion,_that.sdkInt,_that.batteryPercent,_that.lastOnlineAt,_that.linkedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String manufacturer,  String model,  String androidVersion,  int sdkInt,  int? batteryPercent,  DateTime? lastOnlineAt,  DateTime? linkedAt)  $default,) {final _that = this;
switch (_that) {
case _ChildDevice():
return $default(_that.id,_that.name,_that.manufacturer,_that.model,_that.androidVersion,_that.sdkInt,_that.batteryPercent,_that.lastOnlineAt,_that.linkedAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String manufacturer,  String model,  String androidVersion,  int sdkInt,  int? batteryPercent,  DateTime? lastOnlineAt,  DateTime? linkedAt)?  $default,) {final _that = this;
switch (_that) {
case _ChildDevice() when $default != null:
return $default(_that.id,_that.name,_that.manufacturer,_that.model,_that.androidVersion,_that.sdkInt,_that.batteryPercent,_that.lastOnlineAt,_that.linkedAt);case _:
  return null;

}
}

}

/// @nodoc


class _ChildDevice implements ChildDevice {
  const _ChildDevice({required this.id, required this.name, required this.manufacturer, required this.model, required this.androidVersion, required this.sdkInt, this.batteryPercent, this.lastOnlineAt, this.linkedAt});
  

@override final  String id;
@override final  String name;
@override final  String manufacturer;
@override final  String model;
@override final  String androidVersion;
@override final  int sdkInt;
@override final  int? batteryPercent;
@override final  DateTime? lastOnlineAt;
@override final  DateTime? linkedAt;

/// Create a copy of ChildDevice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChildDeviceCopyWith<_ChildDevice> get copyWith => __$ChildDeviceCopyWithImpl<_ChildDevice>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChildDevice&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.manufacturer, manufacturer) || other.manufacturer == manufacturer)&&(identical(other.model, model) || other.model == model)&&(identical(other.androidVersion, androidVersion) || other.androidVersion == androidVersion)&&(identical(other.sdkInt, sdkInt) || other.sdkInt == sdkInt)&&(identical(other.batteryPercent, batteryPercent) || other.batteryPercent == batteryPercent)&&(identical(other.lastOnlineAt, lastOnlineAt) || other.lastOnlineAt == lastOnlineAt)&&(identical(other.linkedAt, linkedAt) || other.linkedAt == linkedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,manufacturer,model,androidVersion,sdkInt,batteryPercent,lastOnlineAt,linkedAt);
}

@override
String toString() {
    return 'ChildDevice(id: $id, name: $name, manufacturer: $manufacturer, model: $model, androidVersion: $androidVersion, sdkInt: $sdkInt, batteryPercent: $batteryPercent, lastOnlineAt: $lastOnlineAt, linkedAt: $linkedAt)';
}


}

/// @nodoc
abstract mixin class _$ChildDeviceCopyWith<$Res> implements $ChildDeviceCopyWith<$Res> {
  factory _$ChildDeviceCopyWith(_ChildDevice value, $Res Function(_ChildDevice) _then) = __$ChildDeviceCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String manufacturer, String model, String androidVersion, int sdkInt, int? batteryPercent, DateTime? lastOnlineAt, DateTime? linkedAt
});




}
/// @nodoc
class __$ChildDeviceCopyWithImpl<$Res>
    implements _$ChildDeviceCopyWith<$Res> {
  __$ChildDeviceCopyWithImpl(this._self, this._then);

  final _ChildDevice _self;
  final $Res Function(_ChildDevice) _then;

/// Create a copy of ChildDevice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? manufacturer = null,Object? model = null,Object? androidVersion = null,Object? sdkInt = null,Object? batteryPercent = freezed,Object? lastOnlineAt = freezed,Object? linkedAt = freezed,}) {
  return _then(_ChildDevice(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,manufacturer: null == manufacturer ? _self.manufacturer : manufacturer // ignore: cast_nullable_to_non_nullable
as String,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,androidVersion: null == androidVersion ? _self.androidVersion : androidVersion // ignore: cast_nullable_to_non_nullable
as String,sdkInt: null == sdkInt ? _self.sdkInt : sdkInt // ignore: cast_nullable_to_non_nullable
as int,batteryPercent: freezed == batteryPercent ? _self.batteryPercent : batteryPercent // ignore: cast_nullable_to_non_nullable
as int?,lastOnlineAt: freezed == lastOnlineAt ? _self.lastOnlineAt : lastOnlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,linkedAt: freezed == linkedAt ? _self.linkedAt : linkedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
