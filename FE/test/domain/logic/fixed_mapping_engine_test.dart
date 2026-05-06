import 'package:flutter_test/flutter_test.dart';
import 'package:demo/domain/entities/semester.dart';
import 'package:demo/domain/entities/fixed_schedule.dart';
import 'package:demo/domain/logic/fixed_mapping_engine.dart';
import 'dart:convert';

void main() {
  group('FixedMappingEngine Tests', () {
    late FixedMappingEngine engine;
    late Semester activeSemester;
    late List<FixedSchedule> schedules;

    setUp(() {
      engine = FixedMappingEngine();
      // Assume month 9 is September. Let's pick 2026-09-01 (Tuesday) to 2026-09-14 (Monday) -> 2 weeks
      activeSemester = Semester(
        id: 1,
        name: 'Fall 2026',
        startDate: DateTime(2026, 9, 1),
        endDate: DateTime(2026, 9, 14),
        isActive: true,
      );

      schedules = [
        const FixedSchedule(
          id: 1,
          categoryId: 1,
          dayOfWeek: 1, // Monday
          startTimeMinutes: 600, // 10:00
          endTimeMinutes: 720, // 12:00
        ),
        const FixedSchedule(
          id: 2,
          categoryId: 2,
          dayOfWeek: 2, // Tuesday
          startTimeMinutes: 840, // 14:00
          endTimeMinutes: 960, // 16:00
        ),
      ];
    });

    test('should map schedules accurately within the semester dates', () {
      final result = engine.mapSchedulesToSemester(activeSemester, schedules);

      // There are two Mondays: Sept 7 and Sept 14
      // There are two Tuesdays: Sept 1 and Sept 8
      expect(result.keys.length, 4);

      // Check Sept 1 (Tuesday)
      final d1 = DateTime(2026, 9, 1);
      expect(result.containsKey(d1), isTrue);
      expect(result[d1]!.length, 1);
      expect(result[d1]!.first.id, 2);

      // Check Sept 7 (Monday)
      final d7 = DateTime(2026, 9, 7);
      expect(result.containsKey(d7), isTrue);
      expect(result[d7]!.length, 1);
      expect(result[d7]!.first.id, 1);

      // Check Sept 15 (Out of bounds)
      final d15 = DateTime(2026, 9, 15);
      expect(result.containsKey(d15), isFalse);
    });

    test('should map NONE recurrence only once using exact date metadata', () {
      final semester = Semester(
        id: 1,
        name: 'April 2026',
        startDate: DateTime(2026, 4, 1),
        endDate: DateTime(2026, 4, 30),
        isActive: true,
      );

      final result = engine.mapSchedulesToSemester(semester, [
        FixedSchedule(
          id: 10,
          categoryId: 3,
          dayOfWeek: DateTime.wednesday,
          startTimeMinutes: 420,
          endTimeMinutes: 480,
          recurrenceRule: 'NONE',
          metaData: jsonEncode({
            'eventName': 'One time',
            'exactDate': DateTime(2026, 4, 8).toIso8601String(),
          }),
        ),
      ]);

      expect(result[DateTime(2026, 4, 8)]?.length, 1);
      expect(result[DateTime(2026, 4, 15)], isNull);
      expect(result[DateTime(2026, 4, 22)], isNull);
      expect(result[DateTime(2026, 4, 29)], isNull);
    });

    test(
      'should treat null recurrence with exactDate metadata as one-time entry',
      () {
        final semester = Semester(
          id: 1,
          name: 'April 2026',
          startDate: DateTime(2026, 4, 1),
          endDate: DateTime(2026, 4, 30),
          isActive: true,
        );

        final result = engine.mapSchedulesToSemester(semester, [
          FixedSchedule(
            id: 12,
            categoryId: 3,
            dayOfWeek: DateTime.wednesday,
            startTimeMinutes: 420,
            endTimeMinutes: 480,
            recurrenceRule: null,
            metaData: jsonEncode({
              'eventName': 'Legacy one time',
              'exactDate': DateTime(2026, 4, 8).toIso8601String(),
            }),
          ),
        ]);

        expect(result[DateTime(2026, 4, 8)]?.length, 1);
        expect(result[DateTime(2026, 4, 15)], isNull);
        expect(result[DateTime(2026, 4, 22)], isNull);
        expect(result[DateTime(2026, 4, 29)], isNull);
      },
    );

    test('should map monthly recurrence from anchor date', () {
      final semester = Semester(
        id: 1,
        name: 'Quarter 2 2026',
        startDate: DateTime(2026, 4, 1),
        endDate: DateTime(2026, 6, 30),
        isActive: true,
      );

      final result = engine.mapSchedulesToSemester(semester, [
        FixedSchedule(
          id: 11,
          categoryId: 1,
          dayOfWeek: DateTime.wednesday,
          startTimeMinutes: 420,
          endTimeMinutes: 480,
          recurrenceRule: 'MONTHLY',
          metaData: jsonEncode({
            'subjectName': 'Monthly review',
            'anchorDate': DateTime(2026, 4, 8).toIso8601String(),
          }),
        ),
      ]);

      expect(result[DateTime(2026, 4, 8)]?.length, 1);
      expect(result[DateTime(2026, 5, 8)]?.length, 1);
      expect(result[DateTime(2026, 6, 8)]?.length, 1);
      expect(result[DateTime(2026, 4, 15)], isNull);
    });
  });
}
