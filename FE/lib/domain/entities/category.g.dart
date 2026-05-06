// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Category _$CategoryFromJson(Map<String, dynamic> json) => _Category(
  id: (json['id'] as num?)?.toInt(),
  semesterId: (json['semesterId'] as num).toInt(),
  name: json['name'] as String,
  type: json['type'] as String,
  color: json['color'] as String,
  metaData: json['metaData'] as String?,
);

Map<String, dynamic> _$CategoryToJson(_Category instance) => <String, dynamic>{
  'id': instance.id,
  'semesterId': instance.semesterId,
  'name': instance.name,
  'type': instance.type,
  'color': instance.color,
  'metaData': instance.metaData,
};
