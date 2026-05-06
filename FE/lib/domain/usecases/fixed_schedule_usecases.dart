import '../entities/fixed_schedule.dart';
import '../repositories/fixed_schedule_repository.dart';

class GetFixedSchedulesByDay {
  final FixedScheduleRepository repository;

  GetFixedSchedulesByDay(this.repository);

  Future<List<FixedSchedule>> call(int dayOfWeek) async {
    return repository.getFixedSchedulesByDay(dayOfWeek);
  }
}

class GetFixedSchedulesBySemester {
  final FixedScheduleRepository repository;

  GetFixedSchedulesBySemester(this.repository);

  Future<List<FixedSchedule>> call(int semesterId) async {
    return repository.getFixedSchedulesBySemester(semesterId);
  }
}

class GetFixedSchedules {
  final FixedScheduleRepository repository;

  GetFixedSchedules(this.repository);

  Future<List<FixedSchedule>> call(int categoryId) async {
    return repository.getFixedSchedules(categoryId);
  }
}

class AddFixedSchedule {
  final FixedScheduleRepository repository;

  AddFixedSchedule(this.repository);

  Future<int> call(FixedSchedule schedule) async {
    return repository.addFixedSchedule(schedule);
  }
}

class UpdateFixedSchedule {
  final FixedScheduleRepository repository;

  UpdateFixedSchedule(this.repository);

  Future<int> call(FixedSchedule schedule) async {
    return repository.updateFixedSchedule(schedule);
  }
}

class DeleteFixedSchedule {
  final FixedScheduleRepository repository;

  DeleteFixedSchedule(this.repository);

  Future<void> call(int id) async {
    return repository.deleteFixedSchedule(id);
  }
}
