import 'package:flutter/foundation.dart' hide Category;

import '../../core/utils/schedule_display_utils.dart';
import '../../core/network/api_client.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/event.dart';
import '../../domain/entities/fixed_schedule.dart';
import '../../domain/entities/semester.dart';
import 'local_data_source.dart';

class ScheduleApiDataSource implements LocalDataSource {
  final ApiClient apiClient;

  ScheduleApiDataSource(this.apiClient);

  @override
  Future<int> addCategory(Category category) async {
    final payload = await apiClient.post('/categories', body: category.toJson());
    return (payload['data']['id'] as num).toInt();
  }

  @override
  Future<int> addEvent(EventEntity event) async {
    final payload = await apiClient.post('/events', body: event.toJson());
    return (payload['data']['id'] as num).toInt();
  }

  @override
  Future<int> addFixedSchedule(FixedSchedule schedule) async {
    debugPrint('[API] Adding fixed schedule: ${schedule.toJson()}');
    final payload = await apiClient.post(
      '/fixed-schedules',
      body: schedule.toJson(),
    );
    debugPrint('[API] Response: $payload');
    final id = (payload['data']['id'] as num).toInt();
    debugPrint('[API] Schedule ID returned: $id');
    return id;
  }

  @override
  Future<int> addSemester(Semester semester) async {
    final payload = await apiClient.post('/semesters', body: semester.toJson());
    return (payload['data']['id'] as num).toInt();
  }

  @override
  Future<int> deleteEvent(int id) async {
    await apiClient.delete('/events/$id');
    return id;
  }

  @override
  Future<int> deleteFixedSchedule(int id) async {
    await apiClient.delete('/fixed-schedules/$id');
    return id;
  }

  @override
  Future<Semester?> getActiveSemester() async {
    final payload = await apiClient.get('/semesters/active');
    final data = payload['data'];
    if (data == null) return null;
    return Semester.fromJson(Map<String, dynamic>.from(data as Map));
  }

  @override
  Future<List<Category>> getCategories(int semesterId) async {
    final payload = await apiClient.get('/semesters/$semesterId/categories');
    return _mapList(
      payload['data'],
      (item) => Category.fromJson(Map<String, dynamic>.from(item as Map)),
    );
  }

  @override
  Future<List<EventEntity>> getEventsByRange(DateTime start, DateTime end) async {
    final payload = await apiClient.get(
      '/events',
      queryParameters: {
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
      },
    );
    return _mapList(
      payload['data'],
      (item) => EventEntity.fromJson(Map<String, dynamic>.from(item as Map)),
    );
  }

  @override
  Future<List<FixedSchedule>> getFixedSchedules(int categoryId) async {
    final payload = await apiClient.get('/categories/$categoryId/fixed-schedules');
    return _mapList(
      payload['data'],
      _mapFixedSchedule,
    );
  }

  @override
  Future<List<FixedSchedule>> getFixedSchedulesByDay(int dayOfWeek) async {
    final payload = await apiClient.get('/fixed-schedules/day/$dayOfWeek');
    return _mapList(
      payload['data'],
      _mapFixedSchedule,
    );
  }

  @override
  Future<List<FixedSchedule>> getFixedSchedulesBySemester(int semesterId) async {
    final payload = await apiClient.get('/semesters/$semesterId/fixed-schedules');
    return _mapList(
      payload['data'],
      _mapFixedSchedule,
    );
  }

  @override
  Future<List<Semester>> getSemesters() async {
    final payload = await apiClient.get('/semesters');
    return _mapList(
      payload['data'],
      (item) => Semester.fromJson(Map<String, dynamic>.from(item as Map)),
    );
  }

  @override
  Future<void> setActiveSemester(int id) async {
    await apiClient.post('/semesters/$id/activate');
  }

  @override
  Future<int> updateCategoryColor(int categoryId, String hexColor) async {
    final payload = await apiClient.patch(
      '/categories/$categoryId/color',
      body: {'color': hexColor},
    );
    return (payload['data']['id'] as num).toInt();
  }

  @override
  Future<int> updateEvent(EventEntity event) async {
    final payload = await apiClient.put('/events/${event.id}', body: event.toJson());
    return (payload['data']['id'] as num).toInt();
  }

  @override
  Future<EventEntity> toggleEventCompletion(int id, bool isDone) async {
    final payload = await apiClient.patch('/events/$id/complete', body: {'isDone': isDone});
    return EventEntity.fromJson(Map<String, dynamic>.from(payload['data'] as Map));
  }

  @override
  Future<int> updateFixedSchedule(FixedSchedule schedule) async {
    final payload = await apiClient.put(
      '/fixed-schedules/${schedule.id}',
      body: schedule.toJson(),
    );
    return (payload['data']['id'] as num).toInt();
  }

  List<T> _mapList<T>(dynamic raw, T Function(dynamic item) mapper) {
    final source = raw as List<dynamic>? ?? const [];
    return source.map(mapper).toList();
  }

  FixedSchedule _mapFixedSchedule(dynamic item) {
    final schedule = FixedSchedule.fromJson(
      Map<String, dynamic>.from(item as Map),
    );

    return schedule.copyWith(
      metaData: ScheduleDisplayUtils.withFixedScheduleSourceId(schedule),
    );
  }
}
