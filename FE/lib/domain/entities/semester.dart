import 'package:freezed_annotation/freezed_annotation.dart';

part 'semester.freezed.dart';
part 'semester.g.dart';

@freezed
abstract class Semester with _$Semester {
  const Semester._();

  const factory Semester({
    int? id,
    required String name,
    required DateTime startDate,
    required DateTime endDate,
    @Default(false) bool isActive,
  }) = _Semester;

  factory Semester.fromJson(Map<String, dynamic> json) =>
      _$SemesterFromJson(json);
}
