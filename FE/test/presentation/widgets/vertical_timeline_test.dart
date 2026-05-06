import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:demo/domain/entities/category.dart';
import 'package:demo/domain/entities/fixed_schedule.dart';
import 'package:demo/presentation/widgets/timeline/vertical_timeline.dart';

void main() {
  testWidgets('VerticalTimeline renders events correctly', (
    WidgetTester tester,
  ) async {
    const categories = [
      Category(
        id: 1,
        semesterId: 1,
        name: 'Học tập',
        type: 'study',
        color: '0xFF3D5AFE',
      ),
    ];
    final schedules = [
      const FixedSchedule(
        id: 1,
        categoryId: 1,
        dayOfWeek: 1,
        startTimeMinutes: 480, // 8:00
        endTimeMinutes: 600, // 10:00
        location: 'Room 101',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VerticalTimeline(
            categories: categories,
            schedules: schedules,
            selectedDate: DateTime(2026, 9, 7), // A Monday
          ),
        ),
      ),
    );

    expect(find.text('Sắp bắt đầu'), findsNWidgets(2));
    expect(find.text('Lịch #1'), findsNWidgets(2));
    expect(find.text('08:00'), findsOneWidget);
    expect(find.text('10:00'), findsOneWidget);
    expect(find.text('Room 101'), findsOneWidget);
  });
}
