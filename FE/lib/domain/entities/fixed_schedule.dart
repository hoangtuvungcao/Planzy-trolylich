import 'package:freezed_annotation/freezed_annotation.dart';

part 'fixed_schedule.freezed.dart';
part 'fixed_schedule.g.dart';

@freezed
abstract class FixedSchedule with _$FixedSchedule {
  const FixedSchedule._();

  const factory FixedSchedule({
    int? id,
    required int categoryId,
    required int dayOfWeek, // 1 (Monday) to 7 (Sunday)
    required int startTimeMinutes, // Minutes since midnight (e.g., 6:00 = 360)
    required int endTimeMinutes,
    String? location,
    String? description, // NEW: Ghi chú/mô tả
    @Default(0) int remindMinutesBefore, // NEW: Nhắc nhở
    String? recurrenceRule, // NEW: Lặp lại
    String? metaData, // Dynamic JSON string for extra fields
  }) = _FixedSchedule;

  factory FixedSchedule.fromJson(Map<String, dynamic> json) =>
      _$FixedScheduleFromJson(json);
}
