import 'dart:convert';
import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../core/notifications/notification_bootstrap.dart';
import '../../core/sync/optimized_notification_sync.dart';
import '../../core/sync/real_time_sync_manager.dart';
import '../../core/utils/schedule_display_utils.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/semester.dart';
import '../../domain/entities/fixed_schedule.dart';
import '../../domain/entities/event.dart';
import '../../domain/usecases/category_usecases.dart';
import '../../domain/usecases/fixed_schedule_usecases.dart';
import '../../domain/usecases/semester_usecases.dart';
import '../../domain/usecases/event_usecases.dart';
import '../../domain/logic/fixed_mapping_engine.dart';
import '../../domain/logic/recurring_event_engine.dart';
import '../../domain/logic/schedule_merge_engine.dart';

// --- Events ---
abstract class TimelineEvent extends Equatable {
  const TimelineEvent();

  @override
  List<Object> get props => [];
}

class LoadTimeline extends TimelineEvent {
  final DateTime date;
  const LoadTimeline(this.date);

  @override
  List<Object> get props => [date];
}

class ChangeSelectedDate extends TimelineEvent {
  final DateTime date;
  const ChangeSelectedDate(this.date);

  @override
  List<Object> get props => [date];
}

class RefreshTimeline extends TimelineEvent {
  final DateTime date;
  const RefreshTimeline(this.date);

  @override
  List<Object> get props => [date];
}

class DeleteScheduleEvent extends TimelineEvent {
  final int scheduleId;
  const DeleteScheduleEvent(this.scheduleId);

  @override
  List<Object> get props => [scheduleId];
}

class DeleteEventEntry extends TimelineEvent {
  final int eventId;
  const DeleteEventEntry(this.eventId);

  @override
  List<Object> get props => [eventId];
}

class ToggleEventComplete extends TimelineEvent {
  final int eventId;
  final bool isDone;
  const ToggleEventComplete(this.eventId, {required this.isDone});

  @override
  List<Object> get props => [eventId, isDone];
}

class ToggleScheduleOccurrenceComplete extends TimelineEvent {
  final FixedSchedule schedule;
  final DateTime date;
  final bool isDone;
  const ToggleScheduleOccurrenceComplete(this.schedule, this.date, {required this.isDone});

  @override
  List<Object> get props => [schedule, date, isDone];
}

class AddScheduleEntry extends TimelineEvent {
  final FixedSchedule schedule;
  const AddScheduleEntry(this.schedule);

  @override
  List<Object> get props => [schedule];
}

class AddEventEntry extends TimelineEvent {
  final EventEntity event;
  const AddEventEntry(this.event);

  @override
  List<Object> get props => [event];
}

// --- States ---
abstract class TimelineState extends Equatable {
  const TimelineState();

  @override
  List<Object?> get props => [];
}

class TimelineInitial extends TimelineState {}

class TimelineLoading extends TimelineState {}

class TimelineLoaded extends TimelineState {
  final DateTime selectedDate;
  final Semester? activeSemester;
  final List<Category> categories;
  final List<FixedSchedule> allSchedules;
  final List<EventEntity> allEvents;
  final Map<DateTime, List<FixedSchedule>> weeklyCache;

  List<FixedSchedule> get currentSchedules {
    final normalizedDate = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );
    return weeklyCache[normalizedDate] ?? [];
  }

  const TimelineLoaded({
    required this.selectedDate,
    required this.activeSemester,
    required this.categories,
    required this.allSchedules,
    required this.allEvents,
    required this.weeklyCache,
  });

  List<ScheduleOccurrence> get occurrences {
    final List<ScheduleOccurrence> items = [];
    for (final entry in weeklyCache.entries) {
      for (final schedule in entry.value) {
        items.add(ScheduleOccurrence(date: entry.key, schedule: schedule));
      }
    }
    items.sort((a, b) => a.start.compareTo(b.start));
    return items;
  }

  @override
  List<Object?> get props => [
    selectedDate,
    activeSemester,
    categories,
    allSchedules,
    allEvents,
    weeklyCache,
  ];
}

class TimelineError extends TimelineState {
  final String message;
  const TimelineError(this.message);

  @override
  List<Object> get props => [message];
}

// --- BLoC ---
class TimelineBloc extends Bloc<TimelineEvent, TimelineState> {
  final GetActiveSemester getActiveSemester;
  final GetCategories getCategories;
  final GetFixedSchedules getFixedSchedules;
  final GetFixedSchedulesBySemester getFixedSchedulesBySemester;
  final GetEventsByRange getEventsByRange;
  final FixedMappingEngine mappingEngine;
  final RecurringEventEngine recurringEventEngine;
  final ScheduleMergeEngine mergeEngine;
  final DeleteFixedSchedule deleteFixedSchedule;
  final DeleteEvent deleteEvent;
  final ToggleEventCompletion toggleEventCompletion;
  final AddFixedSchedule addFixedSchedule;
  final AddEvent addEvent;
  final NotificationBootstrap notificationBootstrap;
  
  // Optimized real-time sync
  final RealTimeSyncManager? syncManager;
  final OptimizedNotificationSync? optimizedNotificationSync;

  TimelineBloc({
    required this.getActiveSemester,
    required this.getCategories,
    required this.getFixedSchedules,
    required this.getFixedSchedulesBySemester,
    required this.getEventsByRange,
    required this.mappingEngine,
    required this.recurringEventEngine,
    required this.mergeEngine,
    required this.deleteFixedSchedule,
    required this.deleteEvent,
    required this.toggleEventCompletion,
    required this.addFixedSchedule,
    required this.addEvent,
    required this.notificationBootstrap,
    this.syncManager,
    this.optimizedNotificationSync,
  }) : super(TimelineInitial()) {
    on<LoadTimeline>(_onLoadTimeline);
    on<ChangeSelectedDate>(_onChangeSelectedDate);
    on<RefreshTimeline>(_onRefreshTimeline);
    on<DeleteScheduleEvent>(_onDeleteSchedule);
    on<DeleteEventEntry>(_onDeleteEvent);
    on<ToggleEventComplete>(_onToggleEventComplete);
    on<ToggleScheduleOccurrenceComplete>(_onToggleScheduleOccurrenceComplete);
    on<AddScheduleEntry>(_onAddSchedule);
    on<AddEventEntry>(_onAddEvent);
    
    // Listen to sync manager callbacks for optimistic updates rollback
    syncManager?.onSyncFailure(_onSyncFailure);
  }
  
  void _onSyncFailure(PendingOperation operation, dynamic error) {
    // Rollback optimistic updates when sync fails
    if (operation.type == SyncOperationType.toggleComplete) {
      final eventId = operation.data['eventId'] as int;
      final originalValue = !(operation.data['isDone'] as bool);
      syncManager?.rollbackOptimisticUpdate('event_$eventId', originalValue);
    }
  }

  Future<void> _onLoadTimeline(
    LoadTimeline event,
    Emitter<TimelineState> emit,
  ) async {
    await _loadTimelineForDate(event.date, emit, showLoading: true);
  }

  Future<void> _onRefreshTimeline(
    RefreshTimeline event,
    Emitter<TimelineState> emit,
  ) async {
    await _loadTimelineForDate(event.date, emit, showLoading: false);
  }

  Future<void> _loadTimelineForDate(
    DateTime date,
    Emitter<TimelineState> emit, {
    required bool showLoading,
  }) async {
    if (showLoading) {
      emit(TimelineLoading());
    }
    try {
      final activeSemester = await getActiveSemester();

      if (activeSemester == null) {
        emit(
          TimelineLoaded(
            selectedDate: date,
            activeSemester: null,
            categories: const [],
            allSchedules: const [],
            allEvents: const [],
            weeklyCache: const {},
          ),
        );
        return;
      }

      final categories = await getCategories(activeSemester.id!);
      final List<FixedSchedule> allSchedules =
          await getFixedSchedulesBySemester(activeSemester.id!);

      final mappedCache = mappingEngine.mapSchedulesToSemester(
        activeSemester,
        allSchedules,
      );

      final List<EventEntity> baseEvents = await getEventsByRange(
        activeSemester.startDate,
        activeSemester.endDate,
      );
      final events = <EventEntity>[];
      for (final event in baseEvents) {
        events.addAll(
          recurringEventEngine.generateForSemester(event, activeSemester),
        );
      }

      final mergedCache = mergeEngine.merge(mappedCache, events);

      emit(
        TimelineLoaded(
          selectedDate: date,
          activeSemester: activeSemester,
          categories: categories,
          allSchedules: allSchedules,
          allEvents: events,
          weeklyCache: mergedCache,
        ),
      );
    } catch (e) {
      emit(TimelineError(e.toString()));
    }
  }

  Future<void> _onChangeSelectedDate(
    ChangeSelectedDate event,
    Emitter<TimelineState> emit,
  ) async {
    if (state is TimelineLoaded) {
      final currentState = state as TimelineLoaded;
      emit(
        TimelineLoaded(
          selectedDate: event.date,
          activeSemester: currentState.activeSemester,
          categories: currentState.categories,
          allSchedules: currentState.allSchedules,
          allEvents: currentState.allEvents,
          weeklyCache: currentState.weeklyCache,
        ),
      );
    } else {
      add(LoadTimeline(event.date));
    }
  }

  Future<void> _onDeleteSchedule(
    DeleteScheduleEvent event,
    Emitter<TimelineState> emit,
  ) async {
    try {
      await deleteFixedSchedule(event.scheduleId);
      await notificationBootstrap.syncUpcomingReminders();
      if (state is TimelineLoaded) {
        add(RefreshTimeline((state as TimelineLoaded).selectedDate));
      } else {
        add(LoadTimeline(DateTime.now()));
      }
    } catch (e) {
      emit(TimelineError(e.toString()));
    }
  }

  Future<void> _onDeleteEvent(
    DeleteEventEntry event,
    Emitter<TimelineState> emit,
  ) async {
    try {
      await deleteEvent(event.eventId);
      await notificationBootstrap.syncUpcomingReminders();
      if (state is TimelineLoaded) {
        add(RefreshTimeline((state as TimelineLoaded).selectedDate));
      } else {
        add(LoadTimeline(DateTime.now()));
      }
    } catch (e) {
      emit(TimelineError(e.toString()));
    }
  }

  Future<void> _onToggleEventComplete(
    ToggleEventComplete event,
    Emitter<TimelineState> emit,
  ) async {
    final currentState = state;
    if (currentState is! TimelineLoaded) return;
    
    try {
      // 1. Optimistic update - cập nhật UI ngay lập tức
      final updatedEvents = _updateEventCompletionState(
        currentState.allEvents,
        event.eventId,
        event.isDone,
      );
      
      final updatedCache = mergeEngine.merge(
        mappingEngine.mapSchedulesToSemester(
          currentState.activeSemester!,
          currentState.allSchedules,
        ),
        updatedEvents,
      );
      
      emit(TimelineLoaded(
        selectedDate: currentState.selectedDate,
        activeSemester: currentState.activeSemester,
        categories: currentState.categories,
        allSchedules: currentState.allSchedules,
        allEvents: updatedEvents,
        weeklyCache: updatedCache,
      ));
      
      // 2. Sync với backend (debounced)
      if (syncManager != null) {
        await syncManager!.toggleEventComplete(
          eventId: event.eventId,
          isDone: event.isDone,
          currentUiState: !event.isDone,
        );
      } else {
        // Fallback to old method
        await toggleEventCompletion(event.eventId, event.isDone);
      }
      
      // 3. Optimized notification sync (incremental)
      if (optimizedNotificationSync != null) {
        optimizedNotificationSync!.markEventChanged(event.eventId);
      } else {
        await notificationBootstrap.syncUpcomingReminders();
      }
      
    } catch (e) {
      // Rollback on error - restore previous state
      emit(currentState);
      emit(TimelineError(e.toString()));
    }
  }
  
  Future<void> _onToggleScheduleOccurrenceComplete(
    ToggleScheduleOccurrenceComplete event,
    Emitter<TimelineState> emit,
  ) async {
    final currentState = state;
    if (currentState is! TimelineLoaded) return;
    
    try {
      final Map<String, dynamic> mergedMeta = {};
      if (event.schedule.metaData != null && event.schedule.metaData!.trim().isNotEmpty) {
        try {
          mergedMeta.addAll(Map<String, dynamic>.from(jsonDecode(event.schedule.metaData!)));
        } catch (_) {}
      }
      mergedMeta['targetFixedScheduleId'] = event.schedule.id;

      final overrideEvent = EventEntity(
        id: -DateTime.now().millisecondsSinceEpoch,
        categoryId: event.schedule.categoryId,
        title: ScheduleDisplayUtils.parse(event.schedule).title,
        startEpoch: ScheduleDisplayUtils.dateTimeAtMinutes(event.date, event.schedule.startTimeMinutes),
        endEpoch: ScheduleDisplayUtils.dateTimeAtMinutes(event.date, event.schedule.endTimeMinutes),
        eventType: ScheduleDisplayUtils.categoryType(currentState.categories, event.schedule.categoryId) ?? 'other',
        isDone: event.isDone,
        isOverride: true,
        metaData: jsonEncode(mergedMeta),
      );
      
      // 1. Cập nhật UI ngay lập tức (Optimistic Update)
      final updatedEvents = List<EventEntity>.from(currentState.allEvents)..add(overrideEvent);
      final updatedCache = mergeEngine.merge(
        mappingEngine.mapSchedulesToSemester(
          currentState.activeSemester!,
          currentState.allSchedules,
        ),
        updatedEvents,
      );
      
      emit(TimelineLoaded(
        selectedDate: currentState.selectedDate,
        activeSemester: currentState.activeSemester,
        categories: currentState.categories,
        allSchedules: currentState.allSchedules,
        allEvents: updatedEvents,
        weeklyCache: updatedCache,
      ));
      
      // 2. Gửi request lên backend ngầm
      await addEvent(overrideEvent.copyWith(id: null)); // Xoá fake ID khi gửi API
      add(RefreshTimeline(currentState.selectedDate));
    } catch (e) {
      debugPrint('[TimelineBloc] Error toggling schedule occurrence: $e');
      emit(TimelineError(e.toString()));
    }
  }

  /// Cập nhật trạng thái hoàn thành trong danh sách events
  List<EventEntity> _updateEventCompletionState(
    List<EventEntity> events,
    int eventId,
    bool isDone,
  ) {
    return events.map((e) {
      if (e.id == eventId) {
        return EventEntity(
          id: e.id,
          categoryId: e.categoryId,
          title: e.title,
          startEpoch: e.startEpoch,
          endEpoch: e.endEpoch,
          eventType: e.eventType,
          isDone: isDone, // Optimistic update
          isOverride: e.isOverride,
          location: e.location,
          description: e.description,
          remindMinutesBefore: e.remindMinutesBefore,
          recurrenceRule: e.recurrenceRule,
          metaData: e.metaData,
        );
      }
      return e;
    }).toList();
  }

  Future<void> _onAddSchedule(
    AddScheduleEntry event,
    Emitter<TimelineState> emit,
  ) async {
    final currentState = state;
    if (currentState is! TimelineLoaded) return;

    try {
      // 1. Call API to add schedule
      debugPrint('[TimelineBloc] Adding schedule: dayOfWeek=${event.schedule.dayOfWeek}, categoryId=${event.schedule.categoryId}');
      final scheduleId = await addFixedSchedule(event.schedule);
      debugPrint('[TimelineBloc] Schedule added with ID: $scheduleId');

      // 2. Optimized notification sync
      if (optimizedNotificationSync != null) {
        optimizedNotificationSync!.markNeedsFullResync();
      } else {
        await notificationBootstrap.syncUpcomingReminders();
      }

      // 3. Reload from week start to update weekly cache
      final weekStart = currentState.selectedDate.subtract(
        Duration(days: currentState.selectedDate.weekday - 1),
      );
      debugPrint('[TimelineBloc] Reloading from week start: $weekStart');
      await _loadTimelineForDate(weekStart, emit, showLoading: false);

      // 4. Change selected date to the day of the added schedule
      final targetDay = weekStart.add(Duration(days: event.schedule.dayOfWeek - 1));
      debugPrint('[TimelineBloc] Changing selected date to: $targetDay (dayOfWeek=${event.schedule.dayOfWeek})');
      add(ChangeSelectedDate(targetDay));
    } catch (e) {
      debugPrint('[TimelineBloc] Error adding schedule: $e');
      emit(TimelineError(e.toString()));
    }
  }

  Future<void> _onAddEvent(
    AddEventEntry event,
    Emitter<TimelineState> emit,
  ) async {
    final currentState = state;
    if (currentState is! TimelineLoaded) return;

    try {
      // 1. Call API to add event
      await addEvent(event.event);

      // 2. Optimized notification sync
      if (optimizedNotificationSync != null) {
        optimizedNotificationSync!.markNeedsFullResync();
      } else {
        await notificationBootstrap.syncUpcomingReminders();
      }

      // 3. Reload from week start to update weekly cache
      final weekStart = currentState.selectedDate.subtract(
        Duration(days: currentState.selectedDate.weekday - 1),
      );
      await _loadTimelineForDate(weekStart, emit, showLoading: false);

      // 4. Change selected date to the event date
      final eventDate = DateTime(
        event.event.startEpoch.year,
        event.event.startEpoch.month,
        event.event.startEpoch.day,
      );
      add(ChangeSelectedDate(eventDate));
    } catch (e) {
      emit(TimelineError(e.toString()));
    }
  }
  
  @override
  Future<void> close() {
    syncManager?.removeCallbacks();
    return super.close();
  }
}
