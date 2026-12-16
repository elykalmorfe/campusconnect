
import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/student_model.dart';

class StudentRemoteDataSource {
  final Dio _dio = DioClient().dio;

  Future<({List<StudentModel> students, int total, int lastPage})>
      getStudents({int page = 1, String search = ''}) async {
    final response = await _dio.get(
      ApiConstants.students,
      queryParameters: {
        'page': page,
        'per_page': ApiConstants.defaultPerPage,
        if (search.isNotEmpty) 'search': search,
      },
    );

    final data = response.data['data'] as List;
    final students = data
        .map((json) => StudentModel.fromJson(json as Map<String, dynamic>))
        .toList();

    return (
      students: students,
      total: response.data['total'] as int,
      lastPage: response.data['last_page'] as int,
    );
  }

  Future<StudentModel> getStudent(int id) async {
    final response = await _dio.get(ApiConstants.student(id));
    return StudentModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }

  Future<StudentModel> createStudent(Map<String, dynamic> data) async {
    final response = await _dio.post(
      ApiConstants.students,
      data: data,
    );
    return StudentModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }

  Future<StudentModel> updateStudent(
    int id,
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.put(
      ApiConstants.student(id),
      data: data,
    );
    return StudentModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }

  Future<void> deleteStudent(int id) async {
    await _dio.delete(ApiConstants.student(id));
  }
}
