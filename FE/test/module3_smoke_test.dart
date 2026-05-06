import 'dart:convert';

import 'package:demo/core/auth/auth_service.dart';
import 'package:demo/core/di/injection_container.dart' as di;
import 'package:demo/domain/entities/event.dart';
import 'package:demo/domain/entities/fixed_schedule.dart';
import 'package:demo/domain/usecases/category_usecases.dart';
import 'package:demo/domain/usecases/event_usecases.dart';
import 'package:demo/domain/usecases/fixed_schedule_usecases.dart';
import 'package:demo/domain/usecases/semester_usecases.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const runApiSmoke = bool.fromEnvironment('RUN_API_SMOKE');

  test(
    'Module 3 smoke: create update delete fixed schedule and event',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      SharedPreferences.setMockInitialValues({});
      await di.init();

      final now = DateTime.now();
      final prefix = 'SMOKE-${now.millisecondsSinceEpoch}';
      final targetDate = DateTime(now.year, now.month, now.day + 1, 9, 0);
      await di.sl<AuthService>().register(
        name: 'Smoke Test',
        email: 'smoke_${now.millisecondsSinceEpoch}@example.com',
        password: 'secret123',
        passwordConfirmation: 'secret123',
      );

      final semester = await di.sl<GetActiveSemester>()();
      expect(semester, isNotNull);
      final categories = await di.sl<GetCategories>()(semester!.id!);
      final studyCategory = categories.firstWhere((item) => item.type == 'study');

      final addFixed = di.sl<AddFixedSchedule>();
      final updateFixed = di.sl<UpdateFixedSchedule>();
      final deleteFixed = di.sl<DeleteFixedSchedule>();
      final byDay = di.sl<GetFixedSchedulesByDay>();

      final addEvent = di.sl<AddEvent>();
      final updateEvent = di.sl<UpdateEvent>();
      final deleteEvent = di.sl<DeleteEvent>();
      final getEventsByRange = di.sl<GetEventsByRange>();

      final fixed = FixedSchedule(
        categoryId: studyCategory.id!,
        dayOfWeek: targetDate.weekday,
        startTimeMinutes: 9 * 60,
        endTimeMinutes: 10 * 60 + 30,
        location: 'Phong smoke',
        description: 'Lich tao boi smoke test',
        remindMinutesBefore: 15,
        recurrenceRule: 'WEEKLY',
        metaData: jsonEncode({
          'subjectName': '$prefix Fixed',
          'teacherName': 'Smoke Bot',
        }),
      );

      final fixedId = await addFixed(fixed);
      final fixedListAfterAdd = await byDay(targetDate.weekday);
      final addedFixed = fixedListAfterAdd.firstWhere(
        (item) => item.id == fixedId,
      );
      expect(addedFixed.location, 'Phong smoke');

      final updatedFixed = addedFixed.copyWith(
        location: 'Phong smoke A2',
        description: 'Da cap nhat qua smoke test',
        startTimeMinutes: 10 * 60,
        endTimeMinutes: 11 * 60,
      );
      await updateFixed(updatedFixed);
      final fixedListAfterUpdate = await byDay(targetDate.weekday);
      final verifiedFixed = fixedListAfterUpdate.firstWhere(
        (item) => item.id == fixedId,
      );
      expect(verifiedFixed.location, 'Phong smoke A2');
      expect(verifiedFixed.startTimeMinutes, 10 * 60);

      final event = EventEntity(
        categoryId: studyCategory.id!,
        title: '$prefix Event',
        startEpoch: targetDate.add(const Duration(hours: 4)),
        endEpoch: targetDate.add(const Duration(hours: 5)),
        eventType: 'deadline',
        location: 'Online',
        description: 'Event smoke test',
        remindMinutesBefore: 30,
        metaData: jsonEncode({'source': 'module3_smoke'}),
      );

      final eventId = await addEvent(event);
      final eventRangeStart = DateTime(
        targetDate.year,
        targetDate.month,
        targetDate.day,
      );
      final eventRangeEnd = eventRangeStart.add(const Duration(days: 1));
      final eventsAfterAdd = await getEventsByRange(
        eventRangeStart,
        eventRangeEnd,
      );
      final addedEvent = eventsAfterAdd.firstWhere(
        (item) => item.id == eventId,
      );
      expect(addedEvent.title, '$prefix Event');

      final updatedEvent = addedEvent.copyWith(
        title: '$prefix Event Updated',
        isDone: true,
        description: 'Da cap nhat qua smoke test',
      );
      await updateEvent(updatedEvent);
      final eventsAfterUpdate = await getEventsByRange(
        eventRangeStart,
        eventRangeEnd,
      );
      final verifiedEvent = eventsAfterUpdate.firstWhere(
        (item) => item.id == eventId,
      );
      expect(verifiedEvent.title, '$prefix Event Updated');
      expect(verifiedEvent.isDone, isTrue);

      await deleteEvent(eventId);
      await deleteFixed(fixedId);

      final finalEvents = await getEventsByRange(
        eventRangeStart,
        eventRangeEnd,
      );
      final finalFixed = await byDay(targetDate.weekday);
      expect(finalEvents.any((item) => item.id == eventId), isFalse);
      expect(finalFixed.any((item) => item.id == fixedId), isFalse);
      await di.sl<AuthService>().logout();
      debugDefaultTargetPlatformOverride = null;
    },
    skip: !runApiSmoke
        ? 'Requires Laravel API server and MySQL. Run with --dart-define=RUN_API_SMOKE=true.'
        : false,
  );
}
