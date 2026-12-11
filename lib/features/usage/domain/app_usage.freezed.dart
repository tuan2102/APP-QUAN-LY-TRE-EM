// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_usage.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppUsage {

 String get packageName; String get appName; AppCategory get category; Duration get usage;
/// Create a copy of AppUsage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppUsageCopyWith<AppUsage> get copyWith => _$AppUsageCopyWithImpl<AppUsage>(this as AppUsage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppUsage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUsage&&(identical(other.packageName, _this.packageName) || other.packageName == _this.packageName)&&(identical(other.appName, _this.appName) || other.appName == _this.appName)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.usage, _this.usage) || other.usage == _this.usage));
}


@override
int get hashCode {
  final _this = this as AppUsage;
  return Object.hash(runtimeType,_this.packageName,_this.appName,_this.category,_this.usage);
}

@override
String toString() {
  final _this = this as AppUsage;
  return 'AppUsage(packageName: ${_this.packageName}, appName: ${_this.appName}, category: ${_this.category}, usage: ${_this.usage})';
}


}

/// @nodoc
abstract mixin class $AppUsageCopyWith<$Res>  {
  factory $AppUsageCopyWith(AppUsage value, $Res Function(AppUsage) _then) = _$AppUsageCopyWithImpl;
@useResult
$Res call({
 String packageName, String appName, AppCategory category, Duration usage
});




}
/// @nodoc
class _$AppUsageCopyWithImpl<$Res>
    implements $AppUsageCopyWith<$Res> {
  _$AppUsageCopyWithImpl(this._self, this._then);

  final AppUsage _self;
  final $Res Function(AppUsage) _then;

/// Create a copy of AppUsage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? packageName = null,Object? appName = null,Object? category = null,Object? usage = null,}) {
  return _then(AppUsage(
packageName: null == packageName ? _self.packageName : packageName // ignore: cast_nullable_to_non_nullable
as String,appName: null == appName ? _self.appName : appName // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as AppCategory,usage: null == usage ? _self.usage : usage // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}

}


/// Adds pattern-matching-related methods to [AppUsage].
extension AppUsagePatterns on AppUsage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppUsage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppUsage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppUsage value)  $default,){
final _that = this;
switch (_that) {
case _AppUsage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppUsage value)?  $default,){
final _that = this;
switch (_that) {
case _AppUsage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String packageName,  String appName,  AppCategory category,  Duration usage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppUsage() when $default != null:
return $default(_that.packageName,_that.appName,_that.category,_that.usage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String packageName,  String appName,  AppCategory category,  Duration usage)  $default,) {final _that = this;
switch (_that) {
case _AppUsage():
return $default(_that.packageName,_that.appName,_that.category,_that.usage);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String packageName,  String appName,  AppCategory category,  Duration usage)?  $default,) {final _that = this;
switch (_that) {
case _AppUsage() when $default != null:
return $default(_that.packageName,_that.appName,_that.category,_that.usage);case _:
  return null;

}
}

}

/// @nodoc


class _AppUsage extends AppUsage {
  const _AppUsage({required this.packageName, required this.appName, required this.category, required this.usage}): super._();
  

@override final  String packageName;
@override final  String appName;
@override final  AppCategory category;
@override final  Duration usage;

/// Create a copy of AppUsage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppUsageCopyWith<_AppUsage> get copyWith => __$AppUsageCopyWithImpl<_AppUsage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppUsage&&(identical(other.packageName, packageName) || other.packageName == packageName)&&(identical(other.appName, appName) || other.appName == appName)&&(identical(other.category, category) || other.category == category)&&(identical(other.usage, usage) || other.usage == usage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,packageName,appName,category,usage);
}

@override
String toString() {
    return 'AppUsage(packageName: $packageName, appName: $appName, category: $category, usage: $usage)';
}


}

/// @nodoc
abstract mixin class _$AppUsageCopyWith<$Res> implements $AppUsageCopyWith<$Res> {
  factory _$AppUsageCopyWith(_AppUsage value, $Res Function(_AppUsage) _then) = __$AppUsageCopyWithImpl;
@override @useResult
$Res call({
 String packageName, String appName, AppCategory category, Duration usage
});




}
/// @nodoc
class __$AppUsageCopyWithImpl<$Res>
    implements _$AppUsageCopyWith<$Res> {
  __$AppUsageCopyWithImpl(this._self, this._then);

  final _AppUsage _self;
  final $Res Function(_AppUsage) _then;

/// Create a copy of AppUsage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? packageName = null,Object? appName = null,Object? category = null,Object? usage = null,}) {
  return _then(_AppUsage(
packageName: null == packageName ? _self.packageName : packageName // ignore: cast_nullable_to_non_nullable
as String,appName: null == appName ? _self.appName : appName // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as AppCategory,usage: null == usage ? _self.usage : usage // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}


}

/// @nodoc
mixin _$DailyUsage {

/// Ngày dạng `yyyy-MM-dd`.
 String get date; List<AppUsage> get apps; DateTime get updatedAt;
/// Create a copy of DailyUsage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailyUsageCopyWith<DailyUsage> get copyWith => _$DailyUsageCopyWithImpl<DailyUsage>(this as DailyUsage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DailyUsage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailyUsage&&(identical(other.date, _this.date) || other.date == _this.date)&&const DeepCollectionEquality().equals(other.apps, _this.apps)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}


@override
int get hashCode {
  final _this = this as DailyUsage;
  return Object.hash(runtimeType,_this.date,const DeepCollectionEquality().hash(_this.apps),_this.updatedAt);
}

@override
String toString() {
  final _this = this as DailyUsage;
  return 'DailyUsage(date: ${_this.date}, apps: ${_this.apps}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $DailyUsageCopyWith<$Res>  {
  factory $DailyUsageCopyWith(DailyUsage value, $Res Function(DailyUsage) _then) = _$DailyUsageCopyWithImpl;
@useResult
$Res call({
 String date, List<AppUsage> apps, DateTime updatedAt
});




}
/// @nodoc
class _$DailyUsageCopyWithImpl<$Res>
    implements $DailyUsageCopyWith<$Res> {
  _$DailyUsageCopyWithImpl(this._self, this._then);

  final DailyUsage _self;
  final $Res Function(DailyUsage) _then;

/// Create a copy of DailyUsage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? apps = null,Object? updatedAt = null,}) {
  return _then(DailyUsage(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,apps: null == apps ? _self.apps : apps // ignore: cast_nullable_to_non_nullable
as List<AppUsage>,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [DailyUsage].
extension DailyUsagePatterns on DailyUsage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DailyUsage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DailyUsage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DailyUsage value)  $default,){
final _that = this;
switch (_that) {
case _DailyUsage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DailyUsage value)?  $default,){
final _that = this;
switch (_that) {
case _DailyUsage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String date,  List<AppUsage> apps,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DailyUsage() when $default != null:
return $default(_that.date,_that.apps,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String date,  List<AppUsage> apps,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _DailyUsage():
return $default(_that.date,_that.apps,_that.updatedAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String date,  List<AppUsage> apps,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _DailyUsage() when $default != null:
return $default(_that.date,_that.apps,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _DailyUsage extends DailyUsage {
  const _DailyUsage({required this.date, required  List<AppUsage> apps, required this.updatedAt}): _apps = apps,super._();
  

/// Ngày dạng `yyyy-MM-dd`.
@override final  String date;
 final  List<AppUsage> _apps;
@override List<AppUsage> get apps {
  if (_apps is EqualUnmodifiableListView) return _apps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_apps);
}

@override final  DateTime updatedAt;

/// Create a copy of DailyUsage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailyUsageCopyWith<_DailyUsage> get copyWith => __$DailyUsageCopyWithImpl<_DailyUsage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailyUsage&&(identical(other.date, date) || other.date == date)&&const DeepCollectionEquality().equals(other.apps, _apps)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,date,const DeepCollectionEquality().hash(_apps),updatedAt);
}

@override
String toString() {
    return 'DailyUsage(date: $date, apps: $apps, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$DailyUsageCopyWith<$Res> implements $DailyUsageCopyWith<$Res> {
  factory _$DailyUsageCopyWith(_DailyUsage value, $Res Function(_DailyUsage) _then) = __$DailyUsageCopyWithImpl;
@override @useResult
$Res call({
 String date, List<AppUsage> apps, DateTime updatedAt
});




}
/// @nodoc
class __$DailyUsageCopyWithImpl<$Res>
    implements _$DailyUsageCopyWith<$Res> {
  __$DailyUsageCopyWithImpl(this._self, this._then);

  final _DailyUsage _self;
  final $Res Function(_DailyUsage) _then;

/// Create a copy of DailyUsage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? apps = null,Object? updatedAt = null,}) {
  return _then(_DailyUsage(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,apps: null == apps ? _self._apps : apps // ignore: cast_nullable_to_non_nullable
as List<AppUsage>,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
