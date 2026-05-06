// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fixed_schedule.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FixedSchedule {

 int? get id; int get categoryId; int get dayOfWeek;// 1 (Monday) to 7 (Sunday)
 int get startTimeMinutes;// Minutes since midnight (e.g., 6:00 = 360)
 int get endTimeMinutes; String? get location; String? get description;// NEW: Ghi chú/mô tả
 int get remindMinutesBefore;// NEW: Nhắc nhở
 String? get recurrenceRule;// NEW: Lặp lại
 String? get metaData;
/// Create a copy of FixedSchedule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FixedScheduleCopyWith<FixedSchedule> get copyWith => _$FixedScheduleCopyWithImpl<FixedSchedule>(this as FixedSchedule, _$identity);

  /// Serializes this FixedSchedule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FixedSchedule&&(identical(other.id, id) || other.id == id)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.dayOfWeek, dayOfWeek) || other.dayOfWeek == dayOfWeek)&&(identical(other.startTimeMinutes, startTimeMinutes) || other.startTimeMinutes == startTimeMinutes)&&(identical(other.endTimeMinutes, endTimeMinutes) || other.endTimeMinutes == endTimeMinutes)&&(identical(other.location, location) || other.location == location)&&(identical(other.description, description) || other.description == description)&&(identical(other.remindMinutesBefore, remindMinutesBefore) || other.remindMinutesBefore == remindMinutesBefore)&&(identical(other.recurrenceRule, recurrenceRule) || other.recurrenceRule == recurrenceRule)&&(identical(other.metaData, metaData) || other.metaData == metaData));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,categoryId,dayOfWeek,startTimeMinutes,endTimeMinutes,location,description,remindMinutesBefore,recurrenceRule,metaData);

@override
String toString() {
  return 'FixedSchedule(id: $id, categoryId: $categoryId, dayOfWeek: $dayOfWeek, startTimeMinutes: $startTimeMinutes, endTimeMinutes: $endTimeMinutes, location: $location, description: $description, remindMinutesBefore: $remindMinutesBefore, recurrenceRule: $recurrenceRule, metaData: $metaData)';
}


}

/// @nodoc
abstract mixin class $FixedScheduleCopyWith<$Res>  {
  factory $FixedScheduleCopyWith(FixedSchedule value, $Res Function(FixedSchedule) _then) = _$FixedScheduleCopyWithImpl;
@useResult
$Res call({
 int? id, int categoryId, int dayOfWeek, int startTimeMinutes, int endTimeMinutes, String? location, String? description, int remindMinutesBefore, String? recurrenceRule, String? metaData
});




}
/// @nodoc
class _$FixedScheduleCopyWithImpl<$Res>
    implements $FixedScheduleCopyWith<$Res> {
  _$FixedScheduleCopyWithImpl(this._self, this._then);

  final FixedSchedule _self;
  final $Res Function(FixedSchedule) _then;

/// Create a copy of FixedSchedule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? categoryId = null,Object? dayOfWeek = null,Object? startTimeMinutes = null,Object? endTimeMinutes = null,Object? location = freezed,Object? description = freezed,Object? remindMinutesBefore = null,Object? recurrenceRule = freezed,Object? metaData = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int,dayOfWeek: null == dayOfWeek ? _self.dayOfWeek : dayOfWeek // ignore: cast_nullable_to_non_nullable
as int,startTimeMinutes: null == startTimeMinutes ? _self.startTimeMinutes : startTimeMinutes // ignore: cast_nullable_to_non_nullable
as int,endTimeMinutes: null == endTimeMinutes ? _self.endTimeMinutes : endTimeMinutes // ignore: cast_nullable_to_non_nullable
as int,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,remindMinutesBefore: null == remindMinutesBefore ? _self.remindMinutesBefore : remindMinutesBefore // ignore: cast_nullable_to_non_nullable
as int,recurrenceRule: freezed == recurrenceRule ? _self.recurrenceRule : recurrenceRule // ignore: cast_nullable_to_non_nullable
as String?,metaData: freezed == metaData ? _self.metaData : metaData // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FixedSchedule].
extension FixedSchedulePatterns on FixedSchedule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FixedSchedule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FixedSchedule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FixedSchedule value)  $default,){
final _that = this;
switch (_that) {
case _FixedSchedule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FixedSchedule value)?  $default,){
final _that = this;
switch (_that) {
case _FixedSchedule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  int categoryId,  int dayOfWeek,  int startTimeMinutes,  int endTimeMinutes,  String? location,  String? description,  int remindMinutesBefore,  String? recurrenceRule,  String? metaData)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FixedSchedule() when $default != null:
return $default(_that.id,_that.categoryId,_that.dayOfWeek,_that.startTimeMinutes,_that.endTimeMinutes,_that.location,_that.description,_that.remindMinutesBefore,_that.recurrenceRule,_that.metaData);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  int categoryId,  int dayOfWeek,  int startTimeMinutes,  int endTimeMinutes,  String? location,  String? description,  int remindMinutesBefore,  String? recurrenceRule,  String? metaData)  $default,) {final _that = this;
switch (_that) {
case _FixedSchedule():
return $default(_that.id,_that.categoryId,_that.dayOfWeek,_that.startTimeMinutes,_that.endTimeMinutes,_that.location,_that.description,_that.remindMinutesBefore,_that.recurrenceRule,_that.metaData);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  int categoryId,  int dayOfWeek,  int startTimeMinutes,  int endTimeMinutes,  String? location,  String? description,  int remindMinutesBefore,  String? recurrenceRule,  String? metaData)?  $default,) {final _that = this;
switch (_that) {
case _FixedSchedule() when $default != null:
return $default(_that.id,_that.categoryId,_that.dayOfWeek,_that.startTimeMinutes,_that.endTimeMinutes,_that.location,_that.description,_that.remindMinutesBefore,_that.recurrenceRule,_that.metaData);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FixedSchedule extends FixedSchedule {
  const _FixedSchedule({this.id, required this.categoryId, required this.dayOfWeek, required this.startTimeMinutes, required this.endTimeMinutes, this.location, this.description, this.remindMinutesBefore = 0, this.recurrenceRule, this.metaData}): super._();
  factory _FixedSchedule.fromJson(Map<String, dynamic> json) => _$FixedScheduleFromJson(json);

@override final  int? id;
@override final  int categoryId;
@override final  int dayOfWeek;
// 1 (Monday) to 7 (Sunday)
@override final  int startTimeMinutes;
// Minutes since midnight (e.g., 6:00 = 360)
@override final  int endTimeMinutes;
@override final  String? location;
@override final  String? description;
// NEW: Ghi chú/mô tả
@override@JsonKey() final  int remindMinutesBefore;
// NEW: Nhắc nhở
@override final  String? recurrenceRule;
// NEW: Lặp lại
@override final  String? metaData;

/// Create a copy of FixedSchedule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FixedScheduleCopyWith<_FixedSchedule> get copyWith => __$FixedScheduleCopyWithImpl<_FixedSchedule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FixedScheduleToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FixedSchedule&&(identical(other.id, id) || other.id == id)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.dayOfWeek, dayOfWeek) || other.dayOfWeek == dayOfWeek)&&(identical(other.startTimeMinutes, startTimeMinutes) || other.startTimeMinutes == startTimeMinutes)&&(identical(other.endTimeMinutes, endTimeMinutes) || other.endTimeMinutes == endTimeMinutes)&&(identical(other.location, location) || other.location == location)&&(identical(other.description, description) || other.description == description)&&(identical(other.remindMinutesBefore, remindMinutesBefore) || other.remindMinutesBefore == remindMinutesBefore)&&(identical(other.recurrenceRule, recurrenceRule) || other.recurrenceRule == recurrenceRule)&&(identical(other.metaData, metaData) || other.metaData == metaData));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,categoryId,dayOfWeek,startTimeMinutes,endTimeMinutes,location,description,remindMinutesBefore,recurrenceRule,metaData);

@override
String toString() {
  return 'FixedSchedule(id: $id, categoryId: $categoryId, dayOfWeek: $dayOfWeek, startTimeMinutes: $startTimeMinutes, endTimeMinutes: $endTimeMinutes, location: $location, description: $description, remindMinutesBefore: $remindMinutesBefore, recurrenceRule: $recurrenceRule, metaData: $metaData)';
}


}

/// @nodoc
abstract mixin class _$FixedScheduleCopyWith<$Res> implements $FixedScheduleCopyWith<$Res> {
  factory _$FixedScheduleCopyWith(_FixedSchedule value, $Res Function(_FixedSchedule) _then) = __$FixedScheduleCopyWithImpl;
@override @useResult
$Res call({
 int? id, int categoryId, int dayOfWeek, int startTimeMinutes, int endTimeMinutes, String? location, String? description, int remindMinutesBefore, String? recurrenceRule, String? metaData
});




}
/// @nodoc
class __$FixedScheduleCopyWithImpl<$Res>
    implements _$FixedScheduleCopyWith<$Res> {
  __$FixedScheduleCopyWithImpl(this._self, this._then);

  final _FixedSchedule _self;
  final $Res Function(_FixedSchedule) _then;

/// Create a copy of FixedSchedule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? categoryId = null,Object? dayOfWeek = null,Object? startTimeMinutes = null,Object? endTimeMinutes = null,Object? location = freezed,Object? description = freezed,Object? remindMinutesBefore = null,Object? recurrenceRule = freezed,Object? metaData = freezed,}) {
  return _then(_FixedSchedule(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int,dayOfWeek: null == dayOfWeek ? _self.dayOfWeek : dayOfWeek // ignore: cast_nullable_to_non_nullable
as int,startTimeMinutes: null == startTimeMinutes ? _self.startTimeMinutes : startTimeMinutes // ignore: cast_nullable_to_non_nullable
as int,endTimeMinutes: null == endTimeMinutes ? _self.endTimeMinutes : endTimeMinutes // ignore: cast_nullable_to_non_nullable
as int,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,remindMinutesBefore: null == remindMinutesBefore ? _self.remindMinutesBefore : remindMinutesBefore // ignore: cast_nullable_to_non_nullable
as int,recurrenceRule: freezed == recurrenceRule ? _self.recurrenceRule : recurrenceRule // ignore: cast_nullable_to_non_nullable
as String?,metaData: freezed == metaData ? _self.metaData : metaData // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
