import '../../domain/entities/event.dart';
import '../../domain/entities/semester.dart';
import '../../domain/logic/fixed_mapping_engine.dart';
import '../../domain/logic/recurring_event_engine.dart';
import '../../domain/logic/schedule_merge_engine.dart';
import '../../domain/usecases/event_usecases.dart';
import '../../domain/usecases/fixed_schedule_usecases.dart';
import '../../domain/usecases/semester_usecases.dart';
import '../utils/schedule_display_utils.dart';
import 'notification_service.dart';

class NotificationBootstrap {
  final NotificationService notificationService;
  final GetActiveSemester getActiveSemester;
  final GetFixedSchedulesBySemester getFixedSchedulesBySemester;
  final GetEventsByRange getEventsByRange;
  final FixedMappingEngine mappingEngine;
  final ScheduleMergeEngine mergeEngine;
  final RecurringEventEngine recurringEventEngine;

  NotificationBootstrap({
    required this.notificationService,
    required this.getActiveSemester,
    required this.getFixedSchedulesBySemester,
    required this.getEventsByRange,
    required this.mappingEngine,
    required this.mergeEngine,
    required this.recurringEventEngine,
  });

  Future<bool> initializeAndCheckStatus() async {
    await notificationService.initialize();
    return notificationService.areNotificationsEnabled();
  }

  Future<bool> requestPermissions() async {
    final granted = await notificationService.requestPermissions();
    if (granted) {
      await syncUpcomingReminders();
    }
    return granted;
  }

  Future<void> syncUpcomingReminders({
    Duration window = const Duration(days: 30),
  }) async {
    final enabled = await notificationService.areNotificationsEnabled();
    if (!enabled) return;

    await notificationService.cancelAllNotifications();

    final semester = await getActiveSemester();
    if (semester == null) return;

    final fixedSchedules = await getFixedSchedulesBySemester(semester.id!);
    final baseEvents = await getEventsByRange(
      semester.startDate,
      semester.endDate,
    );
    final expandedEvents = _expandEvents(baseEvents, semester);
    final mappedCache = mappingEngine.mapSchedulesToSemester(
      semester,
      fixedSchedules,
    );
    final mergedCache = mergeEngine.merge(mappedCache, expandedEvents);

    final now = DateTime.now();
    final maxDate = now.add(window);

    for (final entry in mergedCache.entries) {
      final date = entry.key;
      if (date.isBefore(DateTime(now.year, now.month, now.day)) ||
          date.isAfter(maxDate)) {
        continue;
      }
      for (final schedule in entry.value) {
        if (schedule.remindMinutesBefore <= 0) continue;

        final occurrence = ScheduleOccurrence(date: date, schedule: schedule);
        final reminderTime = occurrence.start.subtract(
          Duration(minutes: schedule.remindMinutesBefore),
        );
        if (!reminderTime.isAfter(now)) continue;

        final info = ScheduleDisplayUtils.parse(schedule);
        final title = info.isEvent ? info.title : 'Sắp diễn ra: ${info.title}';
        final body =
            '${ScheduleDisplayUtils.formatTime(schedule.startTimeMinutes)} - '
            '${ScheduleDisplayUtils.formatTime(schedule.endTimeMinutes)}'
            '${schedule.location?.trim().isNotEmpty == true ? ' tại ${schedule.location}' : ''}';

        await notificationService.scheduleNotification(
          id: '${date.millisecondsSinceEpoch}_${schedule.id}_${info.title}'
              .hashCode,
          title: title,
          body: body,
          scheduledTime: reminderTime,
        );
      }
    }
  }

  List<EventEntity> _expandEvents(List<EventEntity> events, Semester semester) {
    final expanded = <EventEntity>[];
    for (final event in events) {
      expanded.addAll(
        recurringEventEngine.generateForSemester(event, semester),
      );
    }
    return expanded;
  }
}
