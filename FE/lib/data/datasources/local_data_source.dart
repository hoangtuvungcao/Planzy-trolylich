import '../../domain/entities/semester.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fixed_schedule.dart';
import '../../domain/entities/event.dart';

abstract class LocalDataSource {
  Future<List<Semester>> getSemesters();
  Future<Semester?> getActiveSemester();
  Future<int> addSemester(Semester semester);
  Future<void> setActiveSemester(int id);

  Future<List<Category>> getCategories(int semesterId);
  Future<int> addCategory(Category category);
  Future<int> updateCategoryColor(int categoryId, String hexColor);

  Future<List<FixedSchedule>> getFixedSchedules(int categoryId);
  Future<List<FixedSchedule>> getFixedSchedulesBySemester(int semesterId);
  Future<List<FixedSchedule>> getFixedSchedulesByDay(int dayOfWeek);
  Future<int> addFixedSchedule(FixedSchedule schedule);
  Future<int> updateFixedSchedule(FixedSchedule schedule);
  Future<int> deleteFixedSchedule(int id);

  Future<List<EventEntity>> getEventsByRange(DateTime start, DateTime end);
  Future<int> addEvent(EventEntity event);
  Future<int> updateEvent(EventEntity event);
  Future<int> deleteEvent(int id);
  Future<EventEntity> toggleEventCompletion(int id, bool isDone);
}
