import 'dart:async';

import '../../domain/entities/event.dart';
import '../../domain/entities/fixed_schedule.dart';
import '../../domain/entities/semester.dart';
import '../../domain/logic/fixed_mapping_engine.dart';
import '../../domain/logic/recurring_event_engine.dart';
import '../../domain/logic/schedule_merge_engine.dart';
import '../../domain/usecases/event_usecases.dart';
import '../../domain/usecases/fixed_schedule_usecases.dart';
import '../../domain/usecases/semester_usecases.dart';
import '../utils/schedule_display_utils.dart';
import '../notifications/notification_service.dart';

/// Thông tin về một reminder đã được schedule
class ScheduledReminderInfo {
  final int id;
  final DateTime scheduledTime;
  final int eventId;
  final String title;
  final DateTime lastUpdated;

  ScheduledReminderInfo({
    required this.id,
    required this.scheduledTime,
    required this.eventId,
    required this.title,
    required this.lastUpdated,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'scheduledTime': scheduledTime.toIso8601String(),
    'eventId': eventId,
    'title': title,
    'lastUpdated': lastUpdated.toIso8601String(),
  };

  factory ScheduledReminderInfo.fromJson(Map<String, dynamic> json) {
    return ScheduledReminderInfo(
      id: json['id'],
      scheduledTime: DateTime.parse(json['scheduledTime']),
      eventId: json['eventId'],
      title: json['title'],
      lastUpdated: DateTime.parse(json['lastUpdated']),
    );
  }
}

/// Cache cho scheduled reminders để hỗ trợ incremental sync
class ReminderCache {
  final Map<int, ScheduledReminderInfo> _cache = {};
  DateTime _lastFullSync = DateTime(1970);

  List<ScheduledReminderInfo> get all => _cache.values.toList();
  DateTime get lastFullSync => _lastFullSync;

  void add(ScheduledReminderInfo info) {
    _cache[info.id] = info;
  }

  void remove(int id) {
    _cache.remove(id);
  }

  ScheduledReminderInfo? get(int id) => _cache[id];

  void clear() {
    _cache.clear();
    _lastFullSync = DateTime(1970);
  }

  void markFullSync() {
    _lastFullSync = DateTime.now();
  }

  /// Lấy các reminders cho một event cụ thể
  List<ScheduledReminderInfo> getByEventId(int eventId) {
    return _cache.values.where((r) => r.eventId == eventId).toList();
  }
}

/// Optimized Notification Sync - incremental thay vì full resync
class OptimizedNotificationSync {
  final NotificationService notificationService;
  final GetActiveSemester getActiveSemester;
  final GetFixedSchedulesBySemester getFixedSchedulesBySemester;
  final GetEventsByRange getEventsByRange;
  final FixedMappingEngine mappingEngine;
  final ScheduleMergeEngine mergeEngine;
  final RecurringEventEngine recurringEventEngine;

  // Cache
  final ReminderCache _reminderCache = ReminderCache();
  
  // Debounce timer
  Timer? _syncDebounceTimer;
  static const Duration _syncDebounceDelay = Duration(seconds: 2);
  
  // Track pending changes
  final Set<int> _changedEventIds = {};
  final Set<int> _deletedEventIds = {};
  bool _needsFullResync = false;

  OptimizedNotificationSync({
    required this.notificationService,
    required this.getActiveSemester,
    required this.getFixedSchedulesBySemester,
    required this.getEventsByRange,
    required this.mappingEngine,
    required this.mergeEngine,
    required this.recurringEventEngine,
  });

  /// Khởi tạo
  Future<void> initialize() async {
    await notificationService.initialize();
  }

  /// Đánh dấu một event đã thay đổi (cho incremental sync)
  void markEventChanged(int eventId) {
    _changedEventIds.add(eventId);
    _deletedEventIds.remove(eventId);
    _scheduleIncrementalSync();
  }

  /// Đánh dấu một event đã bị xóa
  void markEventDeleted(int eventId) {
    _deletedEventIds.add(eventId);
    _changedEventIds.remove(eventId);
    _cancelRemindersForEvent(eventId);
    _scheduleIncrementalSync();
  }

  /// Đánh dấu cần full resync
  void markNeedsFullResync() {
    _needsFullResync = true;
    _scheduleIncrementalSync();
  }

  /// Sync ngay lập tức (không debounce)
  Future<void> syncNow({
    Duration window = const Duration(days: 30),
  }) async {
    _syncDebounceTimer?.cancel();
    await _performSync(window: window);
  }

  /// Schedule incremental sync với debounce
  void _scheduleIncrementalSync() {
    _syncDebounceTimer?.cancel();
    _syncDebounceTimer = Timer(_syncDebounceDelay, () async {
      await _performSync();
    });
  }

  /// Thực hiện sync
  Future<void> _performSync({
    Duration window = const Duration(days: 30),
  }) async {
    final enabled = await notificationService.areNotificationsEnabled();
    if (!enabled) return;

    try {
      if (_needsFullResync || _reminderCache.lastFullSync.isBefore(
        DateTime.now().subtract(const Duration(hours: 1))
      )) {
        // Full resync
        await _performFullSync(window: window);
        _needsFullResync = false;
        _changedEventIds.clear();
        _deletedEventIds.clear();
      } else if (_changedEventIds.isNotEmpty || _deletedEventIds.isNotEmpty) {
        // Incremental sync
        await _performIncrementalSync(window: window);
      }
    } catch (e) {
      // Nếu incremental thất bại, đánh dấu cần full resync
      _needsFullResync = true;
      rethrow;
    }
  }

  /// Full sync - chỉ chạy khi cần thiết
  Future<void> _performFullSync({
    required Duration window,
  }) async {
    // Hủy tất cả notifications cũ
    await notificationService.cancelAllNotifications();
    _reminderCache.clear();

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

    // Schedule tất cả reminders mới
    for (final entry in mergedCache.entries) {
      final date = entry.key;
      if (date.isBefore(DateTime(now.year, now.month, now.day)) ||
          date.isAfter(maxDate)) {
        continue;
      }

      for (final schedule in entry.value) {
        await _scheduleReminder(schedule, date, now);
      }
    }

    _reminderCache.markFullSync();
  }

  /// Incremental sync - chỉ update những gì thay đổi
  Future<void> _performIncrementalSync({
    required Duration window,
  }) async {
    final semester = await getActiveSemester();
    if (semester == null) return;

    final now = DateTime.now();

    // 1. Xử lý deleted events
    for (final eventId in _deletedEventIds) {
      await _cancelRemindersForEvent(eventId);
    }
    _deletedEventIds.clear();

    // 2. Xử lý changed events
    if (_changedEventIds.isNotEmpty) {
      // Lấy thông tin events đã thay đổi
      final baseEvents = await getEventsByRange(
        semester.startDate,
        semester.endDate,
      );
      
      final changedEvents = baseEvents.where(
        (e) => _changedEventIds.contains(e.id)
      ).toList();

      for (final event in changedEvents) {
        // Hủy reminders cũ cho event này
        await _cancelRemindersForEvent(event.id!);

        // Nếu event chưa hoàn thành, schedule reminders mới
        if (!event.isDone) {
          final expanded = recurringEventEngine.generateForSemester(event, semester);
          for (final instance in expanded) {
            final converted = _eventToSchedule(instance);
            await _scheduleReminder(converted, instance.startEpoch, now);
          }
        }
      }

      _changedEventIds.clear();
    }

    // Cleanup cache - xóa reminders đã quá hạn
    _cleanupExpiredReminders();
  }

  /// Schedule một reminder
  Future<void> _scheduleReminder(
    FixedSchedule schedule,
    DateTime date,
    DateTime now,
  ) async {
    if (schedule.remindMinutesBefore <= 0) return;

    final occurrence = ScheduleOccurrence(date: date, schedule: schedule);
    final reminderTime = occurrence.start.subtract(
      Duration(minutes: schedule.remindMinutesBefore),
    );

    // Không schedule nếu đã quá hạn
    if (!reminderTime.isAfter(now)) return;

    final info = ScheduleDisplayUtils.parse(schedule);
    final title = info.isEvent ? info.title : 'Sắp diễn ra: ${info.title}';
    final body =
        '${ScheduleDisplayUtils.formatTime(schedule.startTimeMinutes)} - '
        '${ScheduleDisplayUtils.formatTime(schedule.endTimeMinutes)}'
        '${schedule.location?.trim().isNotEmpty == true ? ' tại ${schedule.location}' : ''}';

    final id = '${date.millisecondsSinceEpoch}_${schedule.id}_${info.title}'.hashCode;

    await notificationService.scheduleNotification(
      id: id,
      title: title,
      body: body,
      scheduledTime: reminderTime,
    );

    // Cập nhật cache
    _reminderCache.add(ScheduledReminderInfo(
      id: id,
      scheduledTime: reminderTime,
      eventId: schedule.id ?? 0,
      title: title,
      lastUpdated: DateTime.now(),
    ));
  }

  /// Hủy reminders cho một event
  Future<void> _cancelRemindersForEvent(int eventId) async {
    final reminders = _reminderCache.getByEventId(eventId);
    for (final reminder in reminders) {
      await notificationService.cancelNotification(reminder.id);
      _reminderCache.remove(reminder.id);
    }
  }

  /// Cleanup reminders đã quá hạn
  void _cleanupExpiredReminders() {
    final now = DateTime.now();
    final expired = _reminderCache.all.where(
      (r) => r.scheduledTime.isBefore(now)
    ).toList();
    
    for (final reminder in expired) {
      _reminderCache.remove(reminder.id);
    }
  }

  /// Convert EventEntity sang FixedSchedule để schedule reminder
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
      metaData: null,
    );
  }

  /// Expand events với recurrence
  List<EventEntity> _expandEvents(List<EventEntity> events, Semester semester) {
    final expanded = <EventEntity>[];
    for (final event in events) {
      expanded.addAll(
        recurringEventEngine.generateForSemester(event, semester),
      );
    }
    return expanded;
  }

  /// Force full resync
  Future<void> forceFullSync({
    Duration window = const Duration(days: 30),
  }) async {
    _needsFullResync = true;
    await syncNow(window: window);
  }

  /// Lấy thống kê sync
  Map<String, dynamic> getSyncStats() {
    return {
      'totalScheduledReminders': _reminderCache.all.length,
      'pendingChanges': _changedEventIds.length + _deletedEventIds.length,
      'needsFullResync': _needsFullResync,
      'lastFullSync': _reminderCache.lastFullSync.toIso8601String(),
    };
  }

  /// Dispose
  void dispose() {
    _syncDebounceTimer?.cancel();
  }
}

