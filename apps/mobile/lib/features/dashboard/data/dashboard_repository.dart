import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import 'models/job_model.dart';

class DashboardRepository {
  DashboardRepository({required ApiClient apiClient}) : _dio = apiClient.dio;

  final Dio _dio;

  Future<JobModel> createJob({
    required String company,
    required String title,
    String location = '',
    String employmentType = 'Full-time',
    String salary = '',
    String description = '',
    String url = '',
    String status = 'saved',
    String notes = '',
  }) async {
    try {
      final response = await _dio.post(
        '/jobs',
        data: {
          'company': company.trim(),
          'title': title.trim(),
          'location': location.trim(),
          'employmentType': employmentType,
          'salary': salary.trim(),
          'description': description.trim(),
          'url': url.trim(),
          'status': status,
          'notes': notes.trim(),
        },
      );

      return JobModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );
    } on DioException catch (error) {
      throw Exception(_errorMessage(error));
    }
  }

  Future<JobModel> updateJob({
    required String id,
    required String company,
    required String title,
    String location = '',
    String employmentType = 'Full-time',
    String salary = '',
    String description = '',
    String url = '',
    String status = 'saved',
    String notes = '',
  }) async {
    try {
      final response = await _dio.patch(
        '/jobs/$id',
        data: {
          'company': company.trim(),
          'title': title.trim(),
          'location': location.trim(),
          'employmentType': employmentType,
          'salary': salary.trim(),
          'description': description.trim(),
          'url': url.trim(),
          'status': status,
          'notes': notes.trim(),
        },
      );

      return JobModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );
    } on DioException catch (error) {
      throw Exception(_errorMessage(error));
    }
  }

  Future<void> deleteJob(String id) async {
    try {
      await _dio.delete('/jobs/$id');
    } on DioException catch (error) {
      throw Exception(_errorMessage(error));
    }
  }

  Future<List<JobModel>> getJobs() async {
    try {
      final response = await _dio.get('/jobs');

      final data = response.data as List<dynamic>;

      return data
          .map(
            (item) => JobModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    } on DioException catch (error) {
      throw Exception(_errorMessage(error));
    }
  }

  Future<Map<String, dynamic>> getAnalytics() async {
    try {
      final response = await _dio.get('/analytics/overview');

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (error) {
      throw Exception(_errorMessage(error));
    }
  }

  String _errorMessage(DioException error) {
    final responseData = error.response?.data;

    if (responseData is Map && responseData['message'] != null) {
      return responseData['message'].toString();
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'Unable to connect to CareerFlow AI. Check your connection.';
    }

    if (error.response?.statusCode == 401) {
      return 'Your session has expired. Please log in again.';
    }

    return 'Unable to load dashboard data. Please try again.';
  }
}
