import '../entities/fixed_schedule.dart';

abstract class FixedScheduleRepository {
  Future<List<FixedSchedule>> getFixedSchedules(int categoryId);
  Future<List<FixedSchedule>> getFixedSchedulesBySemester(int semesterId);
  Future<List<FixedSchedule>> getFixedSchedulesByDay(int dayOfWeek);
  Future<int> addFixedSchedule(FixedSchedule schedule);
  Future<int> updateFixedSchedule(FixedSchedule schedule);
  Future<void> deleteFixedSchedule(int id);
}
