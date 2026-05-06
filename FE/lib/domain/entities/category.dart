import 'package:freezed_annotation/freezed_annotation.dart';

part 'category.freezed.dart';
part 'category.g.dart';

@freezed
abstract class Category with _$Category {
  const Category._();

  const factory Category({
    int? id,
    required int semesterId,
    required String name,
    required String type, // e.g., 'study', 'work', 'other'
    required String color, // hex code
    String? metaData, // JSON string for extra info like room, address, role
  }) = _Category;

  factory Category.fromJson(Map<String, dynamic> json) =>
      _$CategoryFromJson(json);
}
