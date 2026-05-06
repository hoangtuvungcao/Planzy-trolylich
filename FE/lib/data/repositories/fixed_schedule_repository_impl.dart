import '../../domain/entities/fixed_schedule.dart';
import '../../domain/repositories/fixed_schedule_repository.dart';
import '../datasources/local_data_source.dart';

class FixedScheduleRepositoryImpl implements FixedScheduleRepository {
  final LocalDataSource localDataSource;

  FixedScheduleRepositoryImpl(this.localDataSource);

  @override
  Future<int> addFixedSchedule(FixedSchedule schedule) async {
    return localDataSource.addFixedSchedule(schedule);
  }

  @override
  Future<int> updateFixedSchedule(FixedSchedule schedule) async {
    return localDataSource.updateFixedSchedule(schedule);
  }

  @override
  Future<void> deleteFixedSchedule(int id) async {
    await localDataSource.deleteFixedSchedule(id);
  }

  @override
  Future<List<FixedSchedule>> getFixedSchedules(int categoryId) {
    return localDataSource.getFixedSchedules(categoryId);
  }

  @override
  Future<List<FixedSchedule>> getFixedSchedulesByDay(int dayOfWeek) {
    return localDataSource.getFixedSchedulesByDay(dayOfWeek);
  }

  @override
  Future<List<FixedSchedule>> getFixedSchedulesBySemester(int semesterId) {
    return localDataSource.getFixedSchedulesBySemester(semesterId);
  }
}
