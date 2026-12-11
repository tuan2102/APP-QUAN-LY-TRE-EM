// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'child_rules.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ScheduleWindow {

 ScheduleType get type; List<int> get days; int get startMinute; int get endMinute;
/// Create a copy of ScheduleWindow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleWindowCopyWith<ScheduleWindow> get copyWith => _$ScheduleWindowCopyWithImpl<ScheduleWindow>(this as ScheduleWindow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ScheduleWindow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduleWindow&&(identical(other.type, _this.type) || other.type == _this.type)&&const DeepCollectionEquality().equals(other.days, _this.days)&&(identical(other.startMinute, _this.startMinute) || other.startMinute == _this.startMinute)&&(identical(other.endMinute, _this.endMinute) || other.endMinute == _this.endMinute));
}


@override
int get hashCode {
  final _this = this as ScheduleWindow;
  return Object.hash(runtimeType,_this.type,const DeepCollectionEquality().hash(_this.days),_this.startMinute,_this.endMinute);
}

@override
String toString() {
  final _this = this as ScheduleWindow;
  return 'ScheduleWindow(type: ${_this.type}, days: ${_this.days}, startMinute: ${_this.startMinute}, endMinute: ${_this.endMinute})';
}


}

/// @nodoc
abstract mixin class $ScheduleWindowCopyWith<$Res>  {
  factory $ScheduleWindowCopyWith(ScheduleWindow value, $Res Function(ScheduleWindow) _then) = _$ScheduleWindowCopyWithImpl;
@useResult
$Res call({
 ScheduleType type, List<int> days, int startMinute, int endMinute
});




}
/// @nodoc
class _$ScheduleWindowCopyWithImpl<$Res>
    implements $ScheduleWindowCopyWith<$Res> {
  _$ScheduleWindowCopyWithImpl(this._self, this._then);

  final ScheduleWindow _self;
  final $Res Function(ScheduleWindow) _then;

/// Create a copy of ScheduleWindow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? days = null,Object? startMinute = null,Object? endMinute = null,}) {
  return _then(ScheduleWindow(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ScheduleType,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<int>,startMinute: null == startMinute ? _self.startMinute : startMinute // ignore: cast_nullable_to_non_nullable
as int,endMinute: null == endMinute ? _self.endMinute : endMinute // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ScheduleWindow].
extension ScheduleWindowPatterns on ScheduleWindow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduleWindow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduleWindow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduleWindow value)  $default,){
final _that = this;
switch (_that) {
case _ScheduleWindow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduleWindow value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduleWindow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ScheduleType type,  List<int> days,  int startMinute,  int endMinute)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduleWindow() when $default != null:
return $default(_that.type,_that.days,_that.startMinute,_that.endMinute);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ScheduleType type,  List<int> days,  int startMinute,  int endMinute)  $default,) {final _that = this;
switch (_that) {
case _ScheduleWindow():
return $default(_that.type,_that.days,_that.startMinute,_that.endMinute);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ScheduleType type,  List<int> days,  int startMinute,  int endMinute)?  $default,) {final _that = this;
switch (_that) {
case _ScheduleWindow() when $default != null:
return $default(_that.type,_that.days,_that.startMinute,_that.endMinute);case _:
  return null;

}
}

}

/// @nodoc


class _ScheduleWindow extends ScheduleWindow {
  const _ScheduleWindow({required this.type, required  List<int> days, required this.startMinute, required this.endMinute}): _days = days,super._();
  

@override final  ScheduleType type;
 final  List<int> _days;
@override List<int> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}

@override final  int startMinute;
@override final  int endMinute;

/// Create a copy of ScheduleWindow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleWindowCopyWith<_ScheduleWindow> get copyWith => __$ScheduleWindowCopyWithImpl<_ScheduleWindow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduleWindow&&(identical(other.type, type) || other.type == type)&&const DeepCollectionEquality().equals(other.days, _days)&&(identical(other.startMinute, startMinute) || other.startMinute == startMinute)&&(identical(other.endMinute, endMinute) || other.endMinute == endMinute));
}


@override
int get hashCode {
    return Object.hash(runtimeType,type,const DeepCollectionEquality().hash(_days),startMinute,endMinute);
}

@override
String toString() {
    return 'ScheduleWindow(type: $type, days: $days, startMinute: $startMinute, endMinute: $endMinute)';
}


}

/// @nodoc
abstract mixin class _$ScheduleWindowCopyWith<$Res> implements $ScheduleWindowCopyWith<$Res> {
  factory _$ScheduleWindowCopyWith(_ScheduleWindow value, $Res Function(_ScheduleWindow) _then) = __$ScheduleWindowCopyWithImpl;
@override @useResult
$Res call({
 ScheduleType type, List<int> days, int startMinute, int endMinute
});




}
/// @nodoc
class __$ScheduleWindowCopyWithImpl<$Res>
    implements _$ScheduleWindowCopyWith<$Res> {
  __$ScheduleWindowCopyWithImpl(this._self, this._then);

  final _ScheduleWindow _self;
  final $Res Function(_ScheduleWindow) _then;

/// Create a copy of ScheduleWindow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? days = null,Object? startMinute = null,Object? endMinute = null,}) {
  return _then(_ScheduleWindow(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ScheduleType,days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<int>,startMinute: null == startMinute ? _self.startMinute : startMinute // ignore: cast_nullable_to_non_nullable
as int,endMinute: null == endMinute ? _self.endMinute : endMinute // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$BreakRule {

 bool get enabled; int get afterMinutes; int get breakMinutes;
/// Create a copy of BreakRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BreakRuleCopyWith<BreakRule> get copyWith => _$BreakRuleCopyWithImpl<BreakRule>(this as BreakRule, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BreakRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BreakRule&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.afterMinutes, _this.afterMinutes) || other.afterMinutes == _this.afterMinutes)&&(identical(other.breakMinutes, _this.breakMinutes) || other.breakMinutes == _this.breakMinutes));
}


@override
int get hashCode {
  final _this = this as BreakRule;
  return Object.hash(runtimeType,_this.enabled,_this.afterMinutes,_this.breakMinutes);
}

@override
String toString() {
  final _this = this as BreakRule;
  return 'BreakRule(enabled: ${_this.enabled}, afterMinutes: ${_this.afterMinutes}, breakMinutes: ${_this.breakMinutes})';
}


}

/// @nodoc
abstract mixin class $BreakRuleCopyWith<$Res>  {
  factory $BreakRuleCopyWith(BreakRule value, $Res Function(BreakRule) _then) = _$BreakRuleCopyWithImpl;
@useResult
$Res call({
 bool enabled, int afterMinutes, int breakMinutes
});




}
/// @nodoc
class _$BreakRuleCopyWithImpl<$Res>
    implements $BreakRuleCopyWith<$Res> {
  _$BreakRuleCopyWithImpl(this._self, this._then);

  final BreakRule _self;
  final $Res Function(BreakRule) _then;

/// Create a copy of BreakRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? afterMinutes = null,Object? breakMinutes = null,}) {
  return _then(BreakRule(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,afterMinutes: null == afterMinutes ? _self.afterMinutes : afterMinutes // ignore: cast_nullable_to_non_nullable
as int,breakMinutes: null == breakMinutes ? _self.breakMinutes : breakMinutes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [BreakRule].
extension BreakRulePatterns on BreakRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BreakRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BreakRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BreakRule value)  $default,){
final _that = this;
switch (_that) {
case _BreakRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BreakRule value)?  $default,){
final _that = this;
switch (_that) {
case _BreakRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  int afterMinutes,  int breakMinutes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BreakRule() when $default != null:
return $default(_that.enabled,_that.afterMinutes,_that.breakMinutes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  int afterMinutes,  int breakMinutes)  $default,) {final _that = this;
switch (_that) {
case _BreakRule():
return $default(_that.enabled,_that.afterMinutes,_that.breakMinutes);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  int afterMinutes,  int breakMinutes)?  $default,) {final _that = this;
switch (_that) {
case _BreakRule() when $default != null:
return $default(_that.enabled,_that.afterMinutes,_that.breakMinutes);case _:
  return null;

}
}

}

/// @nodoc


class _BreakRule implements BreakRule {
  const _BreakRule({this.enabled = false, this.afterMinutes = 45, this.breakMinutes = 10});
  

@override@JsonKey() final  bool enabled;
@override@JsonKey() final  int afterMinutes;
@override@JsonKey() final  int breakMinutes;

/// Create a copy of BreakRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BreakRuleCopyWith<_BreakRule> get copyWith => __$BreakRuleCopyWithImpl<_BreakRule>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BreakRule&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.afterMinutes, afterMinutes) || other.afterMinutes == afterMinutes)&&(identical(other.breakMinutes, breakMinutes) || other.breakMinutes == breakMinutes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,enabled,afterMinutes,breakMinutes);
}

@override
String toString() {
    return 'BreakRule(enabled: $enabled, afterMinutes: $afterMinutes, breakMinutes: $breakMinutes)';
}


}

/// @nodoc
abstract mixin class _$BreakRuleCopyWith<$Res> implements $BreakRuleCopyWith<$Res> {
  factory _$BreakRuleCopyWith(_BreakRule value, $Res Function(_BreakRule) _then) = __$BreakRuleCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, int afterMinutes, int breakMinutes
});




}
/// @nodoc
class __$BreakRuleCopyWithImpl<$Res>
    implements _$BreakRuleCopyWith<$Res> {
  __$BreakRuleCopyWithImpl(this._self, this._then);

  final _BreakRule _self;
  final $Res Function(_BreakRule) _then;

/// Create a copy of BreakRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? afterMinutes = null,Object? breakMinutes = null,}) {
  return _then(_BreakRule(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,afterMinutes: null == afterMinutes ? _self.afterMinutes : afterMinutes // ignore: cast_nullable_to_non_nullable
as int,breakMinutes: null == breakMinutes ? _self.breakMinutes : breakMinutes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$ChildRules {

/// Giới hạn tổng mỗi ngày (phút) cho Thứ Hai - Thứ Sáu; null = không giới hạn.
 int? get weekdayLimitMinutes;/// Giới hạn tổng mỗi ngày cho Thứ Bảy, Chủ nhật; null = không giới hạn.
 int? get weekendLimitMinutes; List<ScheduleWindow> get schedules; BreakRule get breakRule;/// Nhắc 20-20-20: mỗi 20 phút nhìn xa 6 m trong 20 giây.
 bool get eyeRestReminder;/// Nhắc trước giờ ngủ 15 phút.
 bool get bedtimeReminder;/// App mới cài bị khóa cho đến khi bố mẹ duyệt.
 bool get lockNewApps;/// Bước 12: dùng camera trước ước lượng khoảng cách mắt - màn hình.
 bool get faceDistanceCheck; DateTime? get updatedAt; String? get updatedBy;
/// Create a copy of ChildRules
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChildRulesCopyWith<ChildRules> get copyWith => _$ChildRulesCopyWithImpl<ChildRules>(this as ChildRules, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChildRules;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChildRules&&(identical(other.weekdayLimitMinutes, _this.weekdayLimitMinutes) || other.weekdayLimitMinutes == _this.weekdayLimitMinutes)&&(identical(other.weekendLimitMinutes, _this.weekendLimitMinutes) || other.weekendLimitMinutes == _this.weekendLimitMinutes)&&const DeepCollectionEquality().equals(other.schedules, _this.schedules)&&(identical(other.breakRule, _this.breakRule) || other.breakRule == _this.breakRule)&&(identical(other.eyeRestReminder, _this.eyeRestReminder) || other.eyeRestReminder == _this.eyeRestReminder)&&(identical(other.bedtimeReminder, _this.bedtimeReminder) || other.bedtimeReminder == _this.bedtimeReminder)&&(identical(other.lockNewApps, _this.lockNewApps) || other.lockNewApps == _this.lockNewApps)&&(identical(other.faceDistanceCheck, _this.faceDistanceCheck) || other.faceDistanceCheck == _this.faceDistanceCheck)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.updatedBy, _this.updatedBy) || other.updatedBy == _this.updatedBy));
}


@override
int get hashCode {
  final _this = this as ChildRules;
  return Object.hash(runtimeType,_this.weekdayLimitMinutes,_this.weekendLimitMinutes,const DeepCollectionEquality().hash(_this.schedules),_this.breakRule,_this.eyeRestReminder,_this.bedtimeReminder,_this.lockNewApps,_this.faceDistanceCheck,_this.updatedAt,_this.updatedBy);
}

@override
String toString() {
  final _this = this as ChildRules;
  return 'ChildRules(weekdayLimitMinutes: ${_this.weekdayLimitMinutes}, weekendLimitMinutes: ${_this.weekendLimitMinutes}, schedules: ${_this.schedules}, breakRule: ${_this.breakRule}, eyeRestReminder: ${_this.eyeRestReminder}, bedtimeReminder: ${_this.bedtimeReminder}, lockNewApps: ${_this.lockNewApps}, faceDistanceCheck: ${_this.faceDistanceCheck}, updatedAt: ${_this.updatedAt}, updatedBy: ${_this.updatedBy})';
}


}

/// @nodoc
abstract mixin class $ChildRulesCopyWith<$Res>  {
  factory $ChildRulesCopyWith(ChildRules value, $Res Function(ChildRules) _then) = _$ChildRulesCopyWithImpl;
@useResult
$Res call({
 int? weekdayLimitMinutes, int? weekendLimitMinutes, List<ScheduleWindow> schedules, BreakRule breakRule, bool eyeRestReminder, bool bedtimeReminder, bool lockNewApps, bool faceDistanceCheck, DateTime? updatedAt, String? updatedBy
});


$BreakRuleCopyWith<$Res> get breakRule;

}
/// @nodoc
class _$ChildRulesCopyWithImpl<$Res>
    implements $ChildRulesCopyWith<$Res> {
  _$ChildRulesCopyWithImpl(this._self, this._then);

  final ChildRules _self;
  final $Res Function(ChildRules) _then;

/// Create a copy of ChildRules
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? weekdayLimitMinutes = freezed,Object? weekendLimitMinutes = freezed,Object? schedules = null,Object? breakRule = null,Object? eyeRestReminder = null,Object? bedtimeReminder = null,Object? lockNewApps = null,Object? faceDistanceCheck = null,Object? updatedAt = freezed,Object? updatedBy = freezed,}) {
  return _then(ChildRules(
weekdayLimitMinutes: freezed == weekdayLimitMinutes ? _self.weekdayLimitMinutes : weekdayLimitMinutes // ignore: cast_nullable_to_non_nullable
as int?,weekendLimitMinutes: freezed == weekendLimitMinutes ? _self.weekendLimitMinutes : weekendLimitMinutes // ignore: cast_nullable_to_non_nullable
as int?,schedules: null == schedules ? _self.schedules : schedules // ignore: cast_nullable_to_non_nullable
as List<ScheduleWindow>,breakRule: null == breakRule ? _self.breakRule : breakRule // ignore: cast_nullable_to_non_nullable
as BreakRule,eyeRestReminder: null == eyeRestReminder ? _self.eyeRestReminder : eyeRestReminder // ignore: cast_nullable_to_non_nullable
as bool,bedtimeReminder: null == bedtimeReminder ? _self.bedtimeReminder : bedtimeReminder // ignore: cast_nullable_to_non_nullable
as bool,lockNewApps: null == lockNewApps ? _self.lockNewApps : lockNewApps // ignore: cast_nullable_to_non_nullable
as bool,faceDistanceCheck: null == faceDistanceCheck ? _self.faceDistanceCheck : faceDistanceCheck // ignore: cast_nullable_to_non_nullable
as bool,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedBy: freezed == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of ChildRules
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BreakRuleCopyWith<$Res> get breakRule {
  
  return $BreakRuleCopyWith<$Res>(_self.breakRule, (value) {
    return _then(_self.copyWith(breakRule: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChildRules].
extension ChildRulesPatterns on ChildRules {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChildRules value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChildRules() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChildRules value)  $default,){
final _that = this;
switch (_that) {
case _ChildRules():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChildRules value)?  $default,){
final _that = this;
switch (_that) {
case _ChildRules() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? weekdayLimitMinutes,  int? weekendLimitMinutes,  List<ScheduleWindow> schedules,  BreakRule breakRule,  bool eyeRestReminder,  bool bedtimeReminder,  bool lockNewApps,  bool faceDistanceCheck,  DateTime? updatedAt,  String? updatedBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChildRules() when $default != null:
return $default(_that.weekdayLimitMinutes,_that.weekendLimitMinutes,_that.schedules,_that.breakRule,_that.eyeRestReminder,_that.bedtimeReminder,_that.lockNewApps,_that.faceDistanceCheck,_that.updatedAt,_that.updatedBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? weekdayLimitMinutes,  int? weekendLimitMinutes,  List<ScheduleWindow> schedules,  BreakRule breakRule,  bool eyeRestReminder,  bool bedtimeReminder,  bool lockNewApps,  bool faceDistanceCheck,  DateTime? updatedAt,  String? updatedBy)  $default,) {final _that = this;
switch (_that) {
case _ChildRules():
return $default(_that.weekdayLimitMinutes,_that.weekendLimitMinutes,_that.schedules,_that.breakRule,_that.eyeRestReminder,_that.bedtimeReminder,_that.lockNewApps,_that.faceDistanceCheck,_that.updatedAt,_that.updatedBy);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? weekdayLimitMinutes,  int? weekendLimitMinutes,  List<ScheduleWindow> schedules,  BreakRule breakRule,  bool eyeRestReminder,  bool bedtimeReminder,  bool lockNewApps,  bool faceDistanceCheck,  DateTime? updatedAt,  String? updatedBy)?  $default,) {final _that = this;
switch (_that) {
case _ChildRules() when $default != null:
return $default(_that.weekdayLimitMinutes,_that.weekendLimitMinutes,_that.schedules,_that.breakRule,_that.eyeRestReminder,_that.bedtimeReminder,_that.lockNewApps,_that.faceDistanceCheck,_that.updatedAt,_that.updatedBy);case _:
  return null;

}
}

}

/// @nodoc


class _ChildRules extends ChildRules {
  const _ChildRules({this.weekdayLimitMinutes, this.weekendLimitMinutes,  List<ScheduleWindow> schedules = const <ScheduleWindow>[], this.breakRule = const BreakRule(), this.eyeRestReminder = true, this.bedtimeReminder = true, this.lockNewApps = false, this.faceDistanceCheck = false, this.updatedAt, this.updatedBy}): _schedules = schedules,super._();
  

/// Giới hạn tổng mỗi ngày (phút) cho Thứ Hai - Thứ Sáu; null = không giới hạn.
@override final  int? weekdayLimitMinutes;
/// Giới hạn tổng mỗi ngày cho Thứ Bảy, Chủ nhật; null = không giới hạn.
@override final  int? weekendLimitMinutes;
 final  List<ScheduleWindow> _schedules;
@override@JsonKey() List<ScheduleWindow> get schedules {
  if (_schedules is EqualUnmodifiableListView) return _schedules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_schedules);
}

@override@JsonKey() final  BreakRule breakRule;
/// Nhắc 20-20-20: mỗi 20 phút nhìn xa 6 m trong 20 giây.
@override@JsonKey() final  bool eyeRestReminder;
/// Nhắc trước giờ ngủ 15 phút.
@override@JsonKey() final  bool bedtimeReminder;
/// App mới cài bị khóa cho đến khi bố mẹ duyệt.
@override@JsonKey() final  bool lockNewApps;
/// Bước 12: dùng camera trước ước lượng khoảng cách mắt - màn hình.
@override@JsonKey() final  bool faceDistanceCheck;
@override final  DateTime? updatedAt;
@override final  String? updatedBy;

/// Create a copy of ChildRules
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChildRulesCopyWith<_ChildRules> get copyWith => __$ChildRulesCopyWithImpl<_ChildRules>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChildRules&&(identical(other.weekdayLimitMinutes, weekdayLimitMinutes) || other.weekdayLimitMinutes == weekdayLimitMinutes)&&(identical(other.weekendLimitMinutes, weekendLimitMinutes) || other.weekendLimitMinutes == weekendLimitMinutes)&&const DeepCollectionEquality().equals(other.schedules, _schedules)&&(identical(other.breakRule, breakRule) || other.breakRule == breakRule)&&(identical(other.eyeRestReminder, eyeRestReminder) || other.eyeRestReminder == eyeRestReminder)&&(identical(other.bedtimeReminder, bedtimeReminder) || other.bedtimeReminder == bedtimeReminder)&&(identical(other.lockNewApps, lockNewApps) || other.lockNewApps == lockNewApps)&&(identical(other.faceDistanceCheck, faceDistanceCheck) || other.faceDistanceCheck == faceDistanceCheck)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.updatedBy, updatedBy) || other.updatedBy == updatedBy));
}


@override
int get hashCode {
    return Object.hash(runtimeType,weekdayLimitMinutes,weekendLimitMinutes,const DeepCollectionEquality().hash(_schedules),breakRule,eyeRestReminder,bedtimeReminder,lockNewApps,faceDistanceCheck,updatedAt,updatedBy);
}

@override
String toString() {
    return 'ChildRules(weekdayLimitMinutes: $weekdayLimitMinutes, weekendLimitMinutes: $weekendLimitMinutes, schedules: $schedules, breakRule: $breakRule, eyeRestReminder: $eyeRestReminder, bedtimeReminder: $bedtimeReminder, lockNewApps: $lockNewApps, faceDistanceCheck: $faceDistanceCheck, updatedAt: $updatedAt, updatedBy: $updatedBy)';
}


}

/// @nodoc
abstract mixin class _$ChildRulesCopyWith<$Res> implements $ChildRulesCopyWith<$Res> {
  factory _$ChildRulesCopyWith(_ChildRules value, $Res Function(_ChildRules) _then) = __$ChildRulesCopyWithImpl;
@override @useResult
$Res call({
 int? weekdayLimitMinutes, int? weekendLimitMinutes, List<ScheduleWindow> schedules, BreakRule breakRule, bool eyeRestReminder, bool bedtimeReminder, bool lockNewApps, bool faceDistanceCheck, DateTime? updatedAt, String? updatedBy
});


@override $BreakRuleCopyWith<$Res> get breakRule;

}
/// @nodoc
class __$ChildRulesCopyWithImpl<$Res>
    implements _$ChildRulesCopyWith<$Res> {
  __$ChildRulesCopyWithImpl(this._self, this._then);

  final _ChildRules _self;
  final $Res Function(_ChildRules) _then;

/// Create a copy of ChildRules
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? weekdayLimitMinutes = freezed,Object? weekendLimitMinutes = freezed,Object? schedules = null,Object? breakRule = null,Object? eyeRestReminder = null,Object? bedtimeReminder = null,Object? lockNewApps = null,Object? faceDistanceCheck = null,Object? updatedAt = freezed,Object? updatedBy = freezed,}) {
  return _then(_ChildRules(
weekdayLimitMinutes: freezed == weekdayLimitMinutes ? _self.weekdayLimitMinutes : weekdayLimitMinutes // ignore: cast_nullable_to_non_nullable
as int?,weekendLimitMinutes: freezed == weekendLimitMinutes ? _self.weekendLimitMinutes : weekendLimitMinutes // ignore: cast_nullable_to_non_nullable
as int?,schedules: null == schedules ? _self._schedules : schedules // ignore: cast_nullable_to_non_nullable
as List<ScheduleWindow>,breakRule: null == breakRule ? _self.breakRule : breakRule // ignore: cast_nullable_to_non_nullable
as BreakRule,eyeRestReminder: null == eyeRestReminder ? _self.eyeRestReminder : eyeRestReminder // ignore: cast_nullable_to_non_nullable
as bool,bedtimeReminder: null == bedtimeReminder ? _self.bedtimeReminder : bedtimeReminder // ignore: cast_nullable_to_non_nullable
as bool,lockNewApps: null == lockNewApps ? _self.lockNewApps : lockNewApps // ignore: cast_nullable_to_non_nullable
as bool,faceDistanceCheck: null == faceDistanceCheck ? _self.faceDistanceCheck : faceDistanceCheck // ignore: cast_nullable_to_non_nullable
as bool,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedBy: freezed == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of ChildRules
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BreakRuleCopyWith<$Res> get breakRule {
  
  return $BreakRuleCopyWith<$Res>(_self.breakRule, (value) {
    return _then(_self.copyWith(breakRule: value));
  });
}
}

// dart format on
