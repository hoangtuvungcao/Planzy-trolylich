import '../entities/semester.dart';

abstract class SemesterRepository {
  Future<List<Semester>> getSemesters();
  Future<Semester?> getActiveSemester();
  Future<int> addSemester(Semester semester);
  Future<void> setActiveSemester(int id);
}
