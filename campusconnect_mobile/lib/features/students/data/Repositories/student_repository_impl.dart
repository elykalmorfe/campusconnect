
import '../../domain/entities/student.dart';
import '../../domain/repositories/student_repository.dart';
import '../datasources/student_remote_ds.dart';
import '../datasources/student_local_ds.dart';
import '../../../../core/errors/app_exception.dart';

class StudentRepositoryImpl implements StudentRepository {
  final StudentRemoteDataSource _remote;
  final StudentLocalDataSource _local;

  StudentRepositoryImpl({
    StudentRemoteDataSource? remote,
    StudentLocalDataSource? local,
  })  : _remote = remote ?? StudentRemoteDataSource(),
        _local = local ?? StudentLocalDataSource();

  @override
  Future<({List<Student> students, int total, int lastPage})>
      getStudents({
    int page = 1,
    String?search,
  }) async {
    try {
      final result = await _remote.getStudents(
        page: page,
        search: search ?? '',
      );

      final models = result.students;

      // Refresh cache on the first unfiltered page.
      if (page == 1 && (search == null || search.isEmpty)) {
        await _local.cacheStudents(models);
      }

      return (
        students: models.map((m) => m.toEntity()).toList(),
        total: result.total,
        lastPage: result.lastPage,
      );
    } on NetworkException {
      // Use cached data if the network fails.
      if (page == 1 && (search == null || search.isEmpty)) {
        final cached = await _local.getCachedStudents();

        if (cached.isNotEmpty) {
          return (
            students: cached.map((m) => m.toEntity()).toList(),
            total: cached.length,
            lastPage: 1,
          );
        }
      }
      rethrow;
    }
  }

  @override
  Future<Student> getStudent(int id) async {
    final model = await _remote.getStudent(id);
    await _local.cacheStudent(model);
    return model.toEntity();
  }

  @override
  Future<Student> createStudent(Map<String, dynamic> data) async {
    final model = await _remote.createStudent(data);
    await _local.cacheStudent(model);
    return model.toEntity();
  }

  @override
  Future<Student> updateStudent(
    int id,
    Map<String, dynamic> data,
  ) async {
    final model = await _remote.updateStudent(id, data);
    await _local.cacheStudent(model);
    return model.toEntity();
  }

  @override
  Future<void> deleteStudent(int id) async {
    await _remote.deleteStudent(id);
    await _local.deleteCachedStudent(id);
  }
}
