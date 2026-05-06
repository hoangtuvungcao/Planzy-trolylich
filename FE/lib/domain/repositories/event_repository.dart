import '../entities/event.dart';

abstract class EventRepository {
  Future<List<EventEntity>> getEventsByRange(DateTime start, DateTime end);
  Future<int> addEvent(EventEntity event);
  Future<int> updateEvent(EventEntity event);
  Future<int> deleteEvent(int id);
  Future<EventEntity> toggleEventCompletion(int id, bool isDone);
}
