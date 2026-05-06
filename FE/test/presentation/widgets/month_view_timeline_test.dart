import 'dart:convert';

import 'package:demo/domain/entities/category.dart';
import 'package:demo/domain/entities/fixed_schedule.dart';
import 'package:demo/presentation/widgets/timeline/month_view_timeline.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('MonthViewTimeline does not repeat one-time entries by weekday', (
    tester,
  ) async {
    final schedule = FixedSchedule(
      id: 1,
      categoryId: 1,
      dayOfWeek: DateTime.thursday,
      startTimeMinutes: 18 * 60,
      endTimeMinutes: 19 * 60,
      metaData: jsonEncode({'subjectName': 'Lịch không lặp'}),
    );
    const category = Category(
      id: 1,
      semesterId: 1,
      name: 'Học tập',
      type: 'study',
      color: '0xFF3D5AFE',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MonthViewTimeline(
            selectedDate: DateTime(2026, 4, 2),
            categories: const [category],
            schedules: [schedule],
            weeklyCache: {
              DateTime(2026, 4, 2): [schedule],
            },
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Lịch không lặp'), findsOneWidget);
    expect(find.text('18:00'), findsOneWidget);
  });
}
