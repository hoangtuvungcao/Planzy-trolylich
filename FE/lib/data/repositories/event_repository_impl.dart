import '../../domain/entities/event.dart';
import '../../domain/repositories/event_repository.dart';
import '../datasources/local_data_source.dart';

class EventRepositoryImpl implements EventRepository {
  final LocalDataSource localDataSource;

  EventRepositoryImpl(this.localDataSource);

  @override
  Future<int> addEvent(EventEntity event) {
    return localDataSource.addEvent(event);
  }

  @override
  Future<int> deleteEvent(int id) {
    return localDataSource.deleteEvent(id);
  }

  @override
  Future<List<EventEntity>> getEventsByRange(DateTime start, DateTime end) {
    return localDataSource.getEventsByRange(start, end);
  }

  @override
  Future<int> updateEvent(EventEntity event) {
    return localDataSource.updateEvent(event);
  }

  @override
  Future<EventEntity> toggleEventCompletion(int id, bool isDone) {
    return localDataSource.toggleEventCompletion(id, isDone);
  }
}
