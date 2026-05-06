// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EventEntity _$EventEntityFromJson(Map<String, dynamic> json) => _EventEntity(
  id: (json['id'] as num?)?.toInt(),
  categoryId: (json['categoryId'] as num).toInt(),
  title: json['title'] as String,
  startEpoch: DateTime.parse(json['startEpoch'] as String),
  endEpoch: DateTime.parse(json['endEpoch'] as String),
  eventType: json['eventType'] as String,
  isDone: json['isDone'] as bool? ?? false,
  isOverride: json['isOverride'] as bool? ?? false,
  location: json['location'] as String?,
  description: json['description'] as String?,
  remindMinutesBefore: (json['remindMinutesBefore'] as num?)?.toInt() ?? 0,
  recurrenceRule: json['recurrenceRule'] as String?,
  metaData: json['metaData'] as String?,
);

Map<String, dynamic> _$EventEntityToJson(_EventEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'categoryId': instance.categoryId,
      'title': instance.title,
      'startEpoch': instance.startEpoch.toIso8601String(),
      'endEpoch': instance.endEpoch.toIso8601String(),
      'eventType': instance.eventType,
      'isDone': instance.isDone,
      'isOverride': instance.isOverride,
      'location': instance.location,
      'description': instance.description,
      'remindMinutesBefore': instance.remindMinutesBefore,
      'recurrenceRule': instance.recurrenceRule,
      'metaData': instance.metaData,
    };
