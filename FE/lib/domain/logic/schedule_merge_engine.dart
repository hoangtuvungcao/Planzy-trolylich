import 'dart:convert';
import '../entities/fixed_schedule.dart';
import '../entities/event.dart';

class ScheduleMergeEngine {
  Map<DateTime, List<FixedSchedule>> merge(
    Map<DateTime, List<FixedSchedule>> fixedMap,
    List<EventEntity> events,
  ) {
    final Map<DateTime, List<FixedSchedule>> result = {};

    fixedMap.forEach((key, value) {
      result[key] = List<FixedSchedule>.from(value);
    });

    for (final event in events) {
      final dateKey = DateTime(
        event.startEpoch.year,
        event.startEpoch.month,
        event.startEpoch.day,
      );

      // Remove fixed schedules of the same category if override is set
      if (event.isOverride && result[dateKey] != null) {
        int? targetFixedScheduleId;
        if (event.metaData != null && event.metaData!.isNotEmpty) {
          try {
            final map = jsonDecode(event.metaData!) as Map;
            targetFixedScheduleId = map['targetFixedScheduleId'] as int?;
          } catch (_) {}
        }

        if (targetFixedScheduleId != null) {
          // Chỉ ghi đè Lịch cứng có ID tương ứng
          result[dateKey] = result[dateKey]!
              .where((s) => s.id != targetFixedScheduleId)
              .toList();
        } else {
          // Fallback: ghi đè theo category
          result[dateKey] = result[dateKey]!
              .where((s) => s.categoryId != event.categoryId)
              .toList();
        }
      }

      final converted = _eventToSchedule(event);
      result.putIfAbsent(dateKey, () => []);
      result[dateKey]!.add(converted);
    }

    return result;
  }

  FixedSchedule _eventToSchedule(EventEntity event) {
    return FixedSchedule(
      id: event.id,
      categoryId: event.categoryId,
      dayOfWeek: event.startEpoch.weekday,
      startTimeMinutes: event.startEpoch.hour * 60 + event.startEpoch.minute,
      endTimeMinutes: event.endEpoch.hour * 60 + event.endEpoch.minute,
      location: event.location,
      description: event.description,
      remindMinutesBefore: event.remindMinutesBefore,
      recurrenceRule: event.recurrenceRule,
      metaData: jsonEncode({
        'kind': 'event',
        'eventId': event.id,
        'eventType': event.eventType,
        'eventTitle': event.title,
        'isOverride': event.isOverride,
        'isDone': event.isDone,
        'rawMeta': event.metaData,
      }),
    );
  }
}
