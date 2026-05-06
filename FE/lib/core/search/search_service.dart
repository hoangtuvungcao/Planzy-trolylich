import '../../domain/entities/event.dart';
import '../../domain/entities/fixed_schedule.dart';

class SearchService {
  /// Search events and fixed schedules
  Future<SearchResult> search(
    String query,
    List<EventEntity> events,
    List<FixedSchedule> schedules,
  ) async {
    if (query.isEmpty) {
      return SearchResult(events: [], schedules: []);
    }

    final lowerQuery = query.toLowerCase();

    final matchedEvents = events.where((event) {
      final description = event.description?.toLowerCase();
      final location = event.location?.toLowerCase();
      return event.title.toLowerCase().contains(lowerQuery) ||
          (description?.contains(lowerQuery) ?? false) ||
          (location?.contains(lowerQuery) ?? false);
    }).toList();

    final matchedSchedules = schedules.where((schedule) {
      final location = schedule.location?.toLowerCase();
      final description = schedule.description?.toLowerCase();
      return (location?.contains(lowerQuery) ?? false) ||
          (description?.contains(lowerQuery) ?? false);
    }).toList();

    return SearchResult(events: matchedEvents, schedules: matchedSchedules);
  }

  /// Filter by event type
  List<EventEntity> filterByType(List<EventEntity> events, String type) {
    return events.where((e) => e.eventType == type).toList();
  }

  /// Filter by date range
  List<EventEntity> filterByDateRange(
    List<EventEntity> events,
    DateTime start,
    DateTime end,
  ) {
    return events.where((e) {
      return !e.startEpoch.isBefore(start) && !e.endEpoch.isAfter(end);
    }).toList();
  }

  /// Filter by category
  List<dynamic> filterByCategory(
    List<EventEntity> events,
    List<FixedSchedule> schedules,
    int categoryId,
  ) {
    final eventResult = events
        .where((e) => e.categoryId == categoryId)
        .toList();
    final scheduleResult = schedules
        .where((s) => s.categoryId == categoryId)
        .toList();
    return [...eventResult, ...scheduleResult];
  }
}

class SearchResult {
  final List<EventEntity> events;
  final List<FixedSchedule> schedules;

  SearchResult({required this.events, required this.schedules});

  bool get isEmpty => events.isEmpty && schedules.isEmpty;

  int get totalCount => events.length + schedules.length;
}
