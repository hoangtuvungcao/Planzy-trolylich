import '../../domain/entities/semester.dart';
import '../../domain/repositories/semester_repository.dart';
import '../datasources/local_data_source.dart';

class SemesterRepositoryImpl implements SemesterRepository {
  final LocalDataSource localDataSource;

  SemesterRepositoryImpl(this.localDataSource);

  @override
  Future<int> addSemester(Semester semester) {
    return localDataSource.addSemester(semester);
  }

  @override
  Future<Semester?> getActiveSemester() {
    return localDataSource.getActiveSemester();
  }

  @override
  Future<List<Semester>> getSemesters() {
    return localDataSource.getSemesters();
  }

  @override
  Future<void> setActiveSemester(int id) {
    return localDataSource.setActiveSemester(id);
  }
}
