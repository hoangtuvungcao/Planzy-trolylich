import '../entities/semester.dart';
import '../repositories/semester_repository.dart';

class GetActiveSemester {
  final SemesterRepository repository;

  GetActiveSemester(this.repository);

  Future<Semester?> call() async {
    return repository.getActiveSemester();
  }
}

class CreateSemester {
  final SemesterRepository repository;

  CreateSemester(this.repository);

  Future<int> call(Semester semester) async {
    return repository.addSemester(semester);
  }
}

class GetSemesters {
  final SemesterRepository repository;

  GetSemesters(this.repository);

  Future<List<Semester>> call() async {
    return repository.getSemesters();
  }
}

class SetActiveSemester {
  final SemesterRepository repository;

  SetActiveSemester(this.repository);

  Future<void> call(int id) async {
    return repository.setActiveSemester(id);
  }
}
