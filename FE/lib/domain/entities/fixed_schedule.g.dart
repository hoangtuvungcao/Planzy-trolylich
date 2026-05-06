// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fixed_schedule.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FixedSchedule _$FixedScheduleFromJson(Map<String, dynamic> json) =>
    _FixedSchedule(
      id: (json['id'] as num?)?.toInt(),
      categoryId: (json['categoryId'] as num).toInt(),
      dayOfWeek: (json['dayOfWeek'] as num).toInt(),
      startTimeMinutes: (json['startTimeMinutes'] as num).toInt(),
      endTimeMinutes: (json['endTimeMinutes'] as num).toInt(),
      location: json['location'] as String?,
      description: json['description'] as String?,
      remindMinutesBefore: (json['remindMinutesBefore'] as num?)?.toInt() ?? 0,
      recurrenceRule: json['recurrenceRule'] as String?,
      metaData: json['metaData'] as String?,
    );

Map<String, dynamic> _$FixedScheduleToJson(_FixedSchedule instance) =>
    <String, dynamic>{
      'id': instance.id,
      'categoryId': instance.categoryId,
      'dayOfWeek': instance.dayOfWeek,
      'startTimeMinutes': instance.startTimeMinutes,
      'endTimeMinutes': instance.endTimeMinutes,
      'location': instance.location,
      'description': instance.description,
      'remindMinutesBefore': instance.remindMinutesBefore,
      'recurrenceRule': instance.recurrenceRule,
      'metaData': instance.metaData,
    };
