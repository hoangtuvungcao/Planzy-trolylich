import 'dart:convert';

import 'package:demo/core/insights/schedule_insight_service.dart';
import 'package:demo/core/utils/schedule_display_utils.dart';
import 'package:demo/domain/entities/fixed_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ScheduleInsightService', () {
    final date = DateTime(2026, 4, 3);
    final occurrences = [
      ScheduleOccurrence(
        date: date,
        schedule: FixedSchedule(
          categoryId: 1,
          dayOfWeek: date.weekday,
          startTimeMinutes: 8 * 60,
          endTimeMinutes: 10 * 60,
          metaData: jsonEncode({'subjectName': 'CSDL'}),
        ),
      ),
      ScheduleOccurrence(
        date: date,
        schedule: FixedSchedule(
          categoryId: 2,
          dayOfWeek: date.weekday,
          startTimeMinutes: 13 * 60,
          endTimeMinutes: 15 * 60,
          metaData: jsonEncode({'jobName': 'Ca lam'}),
        ),
      ),
      ScheduleOccurrence(
        date: DateTime(2026, 4, 4),
        schedule: FixedSchedule(
          categoryId: 3,
          dayOfWeek: DateTime(2026, 4, 4).weekday,
          startTimeMinutes: 18 * 60,
          endTimeMinutes: 19 * 60,
          metaData: jsonEncode({'eventName': 'Hop nhom'}),
        ),
      ),
    ];

    test('finds merged free slots for a date', () {
      final slots = ScheduleInsightService.findFreeSlotsForDate(
        occurrences,
        date,
        minDurationMinutes: 60,
      );

      expect(slots, isNotEmpty);
      expect(slots.first.startMinutes, 6 * 60);
      expect(slots.first.endMinutes, 8 * 60);
      expect(slots[1].startMinutes, 10 * 60);
      expect(slots[1].endMinutes, 13 * 60);
    });

    test('finds the best focus slot in the next days', () {
      final slot = ScheduleInsightService.findBestFocusSlot(
        occurrences,
        date,
        searchDays: 2,
        minDurationMinutes: 90,
      );

      expect(slot, isNotNull);
      expect(slot!.date, DateTime(2026, 4, 4));
      expect(slot.startMinutes, 6 * 60);
      expect(slot.endMinutes, 18 * 60);
    });

    test('finds the lightest day and workload label', () {
      final lightest = ScheduleInsightService.findLightestDay(
        occurrences,
        date,
        days: 2,
      );

      expect(lightest, isNotNull);
      expect(lightest!.date, DateTime(2026, 4, 4));
      expect(lightest.itemCount, 1);
      expect(ScheduleInsightService.workloadLabel(lightest.busyMinutes), 'Nhẹ');
    });
  });
}
