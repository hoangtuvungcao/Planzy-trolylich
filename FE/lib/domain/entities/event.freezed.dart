// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EventEntity {

 int? get id; int get categoryId; String get title; DateTime get startEpoch; DateTime get endEpoch; String get eventType;// exam, deadline, day_off, make_up, overtime, other
 bool get isDone; bool get isOverride; String? get location; String? get description;// NEW: Ghi chú/mô tả
 int get remindMinutesBefore;// NEW: Nhắc nhở (0=tắt, 15/30/60/1440)
 String? get recurrenceRule;// NEW: Lặp lại (DAILY, WEEKLY, MONTHLY, CUSTOM)
 String? get metaData;
/// Create a copy of EventEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventEntityCopyWith<EventEntity> get copyWith => _$EventEntityCopyWithImpl<EventEntity>(this as EventEntity, _$identity);

  /// Serializes this EventEntity to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.title, title) || other.title == title)&&(identical(other.startEpoch, startEpoch) || other.startEpoch == startEpoch)&&(identical(other.endEpoch, endEpoch) || other.endEpoch == endEpoch)&&(identical(other.eventType, eventType) || other.eventType == eventType)&&(identical(other.isDone, isDone) || other.isDone == isDone)&&(identical(other.isOverride, isOverride) || other.isOverride == isOverride)&&(identical(other.location, location) || other.location == location)&&(identical(other.description, description) || other.description == description)&&(identical(other.remindMinutesBefore, remindMinutesBefore) || other.remindMinutesBefore == remindMinutesBefore)&&(identical(other.recurrenceRule, recurrenceRule) || other.recurrenceRule == recurrenceRule)&&(identical(other.metaData, metaData) || other.metaData == metaData));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,categoryId,title,startEpoch,endEpoch,eventType,isDone,isOverride,location,description,remindMinutesBefore,recurrenceRule,metaData);

@override
String toString() {
  return 'EventEntity(id: $id, categoryId: $categoryId, title: $title, startEpoch: $startEpoch, endEpoch: $endEpoch, eventType: $eventType, isDone: $isDone, isOverride: $isOverride, location: $location, description: $description, remindMinutesBefore: $remindMinutesBefore, recurrenceRule: $recurrenceRule, metaData: $metaData)';
}


}

/// @nodoc
abstract mixin class $EventEntityCopyWith<$Res>  {
  factory $EventEntityCopyWith(EventEntity value, $Res Function(EventEntity) _then) = _$EventEntityCopyWithImpl;
@useResult
$Res call({
 int? id, int categoryId, String title, DateTime startEpoch, DateTime endEpoch, String eventType, bool isDone, bool isOverride, String? location, String? description, int remindMinutesBefore, String? recurrenceRule, String? metaData
});




}
/// @nodoc
class _$EventEntityCopyWithImpl<$Res>
    implements $EventEntityCopyWith<$Res> {
  _$EventEntityCopyWithImpl(this._self, this._then);

  final EventEntity _self;
  final $Res Function(EventEntity) _then;

/// Create a copy of EventEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? categoryId = null,Object? title = null,Object? startEpoch = null,Object? endEpoch = null,Object? eventType = null,Object? isDone = null,Object? isOverride = null,Object? location = freezed,Object? description = freezed,Object? remindMinutesBefore = null,Object? recurrenceRule = freezed,Object? metaData = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startEpoch: null == startEpoch ? _self.startEpoch : startEpoch // ignore: cast_nullable_to_non_nullable
as DateTime,endEpoch: null == endEpoch ? _self.endEpoch : endEpoch // ignore: cast_nullable_to_non_nullable
as DateTime,eventType: null == eventType ? _self.eventType : eventType // ignore: cast_nullable_to_non_nullable
as String,isDone: null == isDone ? _self.isDone : isDone // ignore: cast_nullable_to_non_nullable
as bool,isOverride: null == isOverride ? _self.isOverride : isOverride // ignore: cast_nullable_to_non_nullable
as bool,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,remindMinutesBefore: null == remindMinutesBefore ? _self.remindMinutesBefore : remindMinutesBefore // ignore: cast_nullable_to_non_nullable
as int,recurrenceRule: freezed == recurrenceRule ? _self.recurrenceRule : recurrenceRule // ignore: cast_nullable_to_non_nullable
as String?,metaData: freezed == metaData ? _self.metaData : metaData // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [EventEntity].
extension EventEntityPatterns on EventEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventEntity value)  $default,){
final _that = this;
switch (_that) {
case _EventEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventEntity value)?  $default,){
final _that = this;
switch (_that) {
case _EventEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  int categoryId,  String title,  DateTime startEpoch,  DateTime endEpoch,  String eventType,  bool isDone,  bool isOverride,  String? location,  String? description,  int remindMinutesBefore,  String? recurrenceRule,  String? metaData)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventEntity() when $default != null:
return $default(_that.id,_that.categoryId,_that.title,_that.startEpoch,_that.endEpoch,_that.eventType,_that.isDone,_that.isOverride,_that.location,_that.description,_that.remindMinutesBefore,_that.recurrenceRule,_that.metaData);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  int categoryId,  String title,  DateTime startEpoch,  DateTime endEpoch,  String eventType,  bool isDone,  bool isOverride,  String? location,  String? description,  int remindMinutesBefore,  String? recurrenceRule,  String? metaData)  $default,) {final _that = this;
switch (_that) {
case _EventEntity():
return $default(_that.id,_that.categoryId,_that.title,_that.startEpoch,_that.endEpoch,_that.eventType,_that.isDone,_that.isOverride,_that.location,_that.description,_that.remindMinutesBefore,_that.recurrenceRule,_that.metaData);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  int categoryId,  String title,  DateTime startEpoch,  DateTime endEpoch,  String eventType,  bool isDone,  bool isOverride,  String? location,  String? description,  int remindMinutesBefore,  String? recurrenceRule,  String? metaData)?  $default,) {final _that = this;
switch (_that) {
case _EventEntity() when $default != null:
return $default(_that.id,_that.categoryId,_that.title,_that.startEpoch,_that.endEpoch,_that.eventType,_that.isDone,_that.isOverride,_that.location,_that.description,_that.remindMinutesBefore,_that.recurrenceRule,_that.metaData);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EventEntity extends EventEntity {
  const _EventEntity({this.id, required this.categoryId, required this.title, required this.startEpoch, required this.endEpoch, required this.eventType, this.isDone = false, this.isOverride = false, this.location, this.description, this.remindMinutesBefore = 0, this.recurrenceRule, this.metaData}): super._();
  factory _EventEntity.fromJson(Map<String, dynamic> json) => _$EventEntityFromJson(json);

@override final  int? id;
@override final  int categoryId;
@override final  String title;
@override final  DateTime startEpoch;
@override final  DateTime endEpoch;
@override final  String eventType;
// exam, deadline, day_off, make_up, overtime, other
@override@JsonKey() final  bool isDone;
@override@JsonKey() final  bool isOverride;
@override final  String? location;
@override final  String? description;
// NEW: Ghi chú/mô tả
@override@JsonKey() final  int remindMinutesBefore;
// NEW: Nhắc nhở (0=tắt, 15/30/60/1440)
@override final  String? recurrenceRule;
// NEW: Lặp lại (DAILY, WEEKLY, MONTHLY, CUSTOM)
@override final  String? metaData;

/// Create a copy of EventEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventEntityCopyWith<_EventEntity> get copyWith => __$EventEntityCopyWithImpl<_EventEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventEntityToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.title, title) || other.title == title)&&(identical(other.startEpoch, startEpoch) || other.startEpoch == startEpoch)&&(identical(other.endEpoch, endEpoch) || other.endEpoch == endEpoch)&&(identical(other.eventType, eventType) || other.eventType == eventType)&&(identical(other.isDone, isDone) || other.isDone == isDone)&&(identical(other.isOverride, isOverride) || other.isOverride == isOverride)&&(identical(other.location, location) || other.location == location)&&(identical(other.description, description) || other.description == description)&&(identical(other.remindMinutesBefore, remindMinutesBefore) || other.remindMinutesBefore == remindMinutesBefore)&&(identical(other.recurrenceRule, recurrenceRule) || other.recurrenceRule == recurrenceRule)&&(identical(other.metaData, metaData) || other.metaData == metaData));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,categoryId,title,startEpoch,endEpoch,eventType,isDone,isOverride,location,description,remindMinutesBefore,recurrenceRule,metaData);

@override
String toString() {
  return 'EventEntity(id: $id, categoryId: $categoryId, title: $title, startEpoch: $startEpoch, endEpoch: $endEpoch, eventType: $eventType, isDone: $isDone, isOverride: $isOverride, location: $location, description: $description, remindMinutesBefore: $remindMinutesBefore, recurrenceRule: $recurrenceRule, metaData: $metaData)';
}


}

/// @nodoc
abstract mixin class _$EventEntityCopyWith<$Res> implements $EventEntityCopyWith<$Res> {
  factory _$EventEntityCopyWith(_EventEntity value, $Res Function(_EventEntity) _then) = __$EventEntityCopyWithImpl;
@override @useResult
$Res call({
 int? id, int categoryId, String title, DateTime startEpoch, DateTime endEpoch, String eventType, bool isDone, bool isOverride, String? location, String? description, int remindMinutesBefore, String? recurrenceRule, String? metaData
});




}
/// @nodoc
class __$EventEntityCopyWithImpl<$Res>
    implements _$EventEntityCopyWith<$Res> {
  __$EventEntityCopyWithImpl(this._self, this._then);

  final _EventEntity _self;
  final $Res Function(_EventEntity) _then;

/// Create a copy of EventEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? categoryId = null,Object? title = null,Object? startEpoch = null,Object? endEpoch = null,Object? eventType = null,Object? isDone = null,Object? isOverride = null,Object? location = freezed,Object? description = freezed,Object? remindMinutesBefore = null,Object? recurrenceRule = freezed,Object? metaData = freezed,}) {
  return _then(_EventEntity(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startEpoch: null == startEpoch ? _self.startEpoch : startEpoch // ignore: cast_nullable_to_non_nullable
as DateTime,endEpoch: null == endEpoch ? _self.endEpoch : endEpoch // ignore: cast_nullable_to_non_nullable
as DateTime,eventType: null == eventType ? _self.eventType : eventType // ignore: cast_nullable_to_non_nullable
as String,isDone: null == isDone ? _self.isDone : isDone // ignore: cast_nullable_to_non_nullable
as bool,isOverride: null == isOverride ? _self.isOverride : isOverride // ignore: cast_nullable_to_non_nullable
as bool,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,remindMinutesBefore: null == remindMinutesBefore ? _self.remindMinutesBefore : remindMinutesBefore // ignore: cast_nullable_to_non_nullable
as int,recurrenceRule: freezed == recurrenceRule ? _self.recurrenceRule : recurrenceRule // ignore: cast_nullable_to_non_nullable
as String?,metaData: freezed == metaData ? _self.metaData : metaData // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
