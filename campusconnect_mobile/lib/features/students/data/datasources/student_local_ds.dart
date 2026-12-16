
import 'package:hive/hive.dart';
import '../models/student_model.dart';

class StudentLocalDataSource {
  static const String boxName = 'students_cache';

  Future<Box<StudentModel>> get _box async =>
      await Hive.openBox<StudentModel>(boxName);

  Future<List<StudentModel>> getCachedStudents() async {
    final box = await _box;
    return box.values.toList();
  }

  Future<void> cacheStudents(List<StudentModel> students) async {
    final box = await _box;
    await box.clear();

    for (final student in students) {
      await box.put(student.id, student);
    }
  }

  Future<void> cacheStudent(StudentModel student) async {
    final box = await _box;
    await box.put(student.id, student);
  }

  Future<void> deleteCachedStudent(int id) async {
    final box = await _box;
    await box.delete(id);
  }

  Future<void> clearCache() async {
    final box = await _box;
    await box.clear();
  }
}
