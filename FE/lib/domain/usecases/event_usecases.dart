import '../entities/event.dart';
import '../repositories/event_repository.dart';

class GetEventsByRange {
  final EventRepository repository;
  GetEventsByRange(this.repository);

  Future<List<EventEntity>> call(DateTime start, DateTime end) {
    return repository.getEventsByRange(start, end);
  }
}

class AddEvent {
  final EventRepository repository;
  AddEvent(this.repository);

  Future<int> call(EventEntity event) => repository.addEvent(event);
}

class UpdateEvent {
  final EventRepository repository;
  UpdateEvent(this.repository);

  Future<int> call(EventEntity event) => repository.updateEvent(event);
}

class DeleteEvent {
  final EventRepository repository;
  DeleteEvent(this.repository);

  Future<int> call(int id) => repository.deleteEvent(id);
}

class ToggleEventCompletion {
  final EventRepository repository;
  ToggleEventCompletion(this.repository);

  Future<EventEntity> call(int id, bool isDone) => repository.toggleEventCompletion(id, isDone);
}
