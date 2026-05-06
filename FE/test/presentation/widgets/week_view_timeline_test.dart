import 'dart:convert';

import 'package:demo/domain/entities/category.dart';
import 'package:demo/domain/entities/fixed_schedule.dart';
import 'package:demo/presentation/widgets/timeline/week_view_timeline.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('WeekViewTimeline renders all schedules in weekly agenda', (
    tester,
  ) async {
    final schedule = FixedSchedule(
      id: 1,
      categoryId: 1,
      dayOfWeek: DateTime.wednesday,
      startTimeMinutes: 7 * 60,
      endTimeMinutes: 10 * 60,
      location: 'Room 101',
      metaData: jsonEncode({'subjectName': 'Toán rời rạc'}),
    );
    final secondSchedule = FixedSchedule(
      id: 2,
      categoryId: 1,
      dayOfWeek: DateTime.wednesday,
      startTimeMinutes: 18 * 60,
      endTimeMinutes: 20 * 60,
      location: 'Room 202',
      metaData: jsonEncode({'subjectName': 'Lịch học buổi tối 2'}),
    );

    const categories = [
      Category(
        id: 1,
        semesterId: 1,
        name: 'Học tập',
        type: 'study',
        color: '0xFF3D5AFE',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 420,
            height: 900,
            child: WeekViewTimeline(
              schedules: const [],
              categories: categories,
              selectedDate: DateTime(2026, 4, 8),
              weeklyCache: {
                DateTime(2026, 4, 8): [schedule, secondSchedule],
              },
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Toán rời rạc'), findsOneWidget);
    expect(find.text('Lịch học buổi tối 2'), findsOneWidget);
    expect(find.text('07:00 - 10:00'), findsOneWidget);
    expect(find.text('18:00 - 20:00'), findsOneWidget);
    expect(find.text('Địa điểm: Room 101'), findsOneWidget);
    expect(find.text('Địa điểm: Room 202'), findsOneWidget);
  });
}
