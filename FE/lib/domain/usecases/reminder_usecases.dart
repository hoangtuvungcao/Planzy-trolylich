import '../../domain/entities/event.dart';
import '../../domain/entities/fixed_schedule.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/utils/schedule_display_utils.dart';

class ScheduleReminderUsecase {
  final NotificationService notificationService;

  ScheduleReminderUsecase(this.notificationService);

  /// Schedule reminder for event
  Future<void> scheduleEventReminder(EventEntity event) async {
    if (event.remindMinutesBefore <= 0) return;

    final reminderTime = event.startEpoch.subtract(
      Duration(minutes: event.remindMinutesBefore),
    );

    // Don't schedule if reminder time is in the past
    if (reminderTime.isBefore(DateTime.now())) return;

    await notificationService.scheduleNotification(
      id: event.id?.hashCode ?? event.title.hashCode,
      title: 'Sắp diễn ra: ${event.title}',
      body:
          '${_formatReminderTime(event.remindMinutesBefore)} trước - '
          '${_formatTime(event.startEpoch)} tại ${event.location ?? "Chưa xác định"}',
      scheduledTime: reminderTime,
    );
  }

  /// Schedule reminder for fixed schedule
  Future<void> scheduleFixedScheduleReminder(
    FixedSchedule schedule,
    DateTime forDate,
  ) async {
    if (schedule.remindMinutesBefore <= 0) return;

    final eventStart = ScheduleDisplayUtils.dateTimeAtMinutes(
      forDate,
      schedule.startTimeMinutes,
    );

    final reminderTime = eventStart.subtract(
      Duration(minutes: schedule.remindMinutesBefore),
    );

    if (reminderTime.isBefore(DateTime.now())) return;

    await notificationService.scheduleNotification(
      id: '${schedule.id}_${forDate.millisecondsSinceEpoch}'.hashCode,
      title: 'Sắp diễn ra: Lịch học #${schedule.id}',
      body:
          '${_formatReminderTime(schedule.remindMinutesBefore)} trước - '
          '${_formatTime(eventStart)} tại ${schedule.location ?? "Chưa xác định"}',
      scheduledTime: reminderTime,
    );
  }

  String _formatReminderTime(int minutes) {
    if (minutes < 60) {
      return '$minutes phút';
    } else if (minutes < 1440) {
      return '${minutes ~/ 60} giờ';
    } else {
      return '${minutes ~/ 1440} ngày';
    }
  }

  String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

class CancelReminderUsecase {
  final NotificationService notificationService;

  CancelReminderUsecase(this.notificationService);

  Future<void> cancelEventReminder(EventEntity event) async {
    await notificationService.cancelNotification(
      event.id?.hashCode ?? event.title.hashCode,
    );
  }

  Future<void> cancelFixedScheduleReminder(
    FixedSchedule schedule,
    DateTime forDate,
  ) async {
    await notificationService.cancelNotification(
      '${schedule.id}_${forDate.millisecondsSinceEpoch}'.hashCode,
    );
  }
}
