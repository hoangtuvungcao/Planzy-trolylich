import 'package:freezed_annotation/freezed_annotation.dart';

part 'event.freezed.dart';
part 'event.g.dart';

@freezed
abstract class EventEntity with _$EventEntity {
  const factory EventEntity({
    int? id,
    required int categoryId,
    required String title,
    required DateTime startEpoch,
    required DateTime endEpoch,
    required String
    eventType, // exam, deadline, day_off, make_up, overtime, other
    @Default(false) bool isDone,
    @Default(false) bool isOverride,
    String? location,
    String? description, // NEW: Ghi chú/mô tả
    @Default(0) int remindMinutesBefore, // NEW: Nhắc nhở (0=tắt, 15/30/60/1440)
    String? recurrenceRule, // NEW: Lặp lại (DAILY, WEEKLY, MONTHLY, CUSTOM)
    String? metaData,
  }) = _EventEntity;

  const EventEntity._();

  factory EventEntity.fromJson(Map<String, dynamic> json) =>
      _$EventEntityFromJson(json);
}
