// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'semester.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Semester _$SemesterFromJson(Map<String, dynamic> json) => _Semester(
  id: (json['id'] as num?)?.toInt(),
  name: json['name'] as String,
  startDate: DateTime.parse(json['startDate'] as String),
  endDate: DateTime.parse(json['endDate'] as String),
  isActive: json['isActive'] as bool? ?? false,
);

Map<String, dynamic> _$SemesterToJson(_Semester instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'startDate': instance.startDate.toIso8601String(),
  'endDate': instance.endDate.toIso8601String(),
  'isActive': instance.isActive,
};
