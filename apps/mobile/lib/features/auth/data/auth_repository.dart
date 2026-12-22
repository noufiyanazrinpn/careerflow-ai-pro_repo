import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/network/api_client.dart';

class AuthRepository {
  final ApiClient _apiClient;
  final FlutterSecureStorage _storage;

  AuthRepository({
    required ApiClient apiClient,
    FlutterSecureStorage? storage,
  })  : _apiClient = apiClient,
        _storage = storage ?? const FlutterSecureStorage();

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      return await _saveSession(response.data);
    } on DioException catch (error) {
      throw Exception(_errorMessage(error));
    }
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        '/auth/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
        },
      );

      return await _saveSession(response.data);
    } on DioException catch (error) {
      throw Exception(_errorMessage(error));
    }
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final response = await _apiClient.dio.get('/auth/me');

      final data = Map<String, dynamic>.from(response.data);

      return Map<String, dynamic>.from(data['user']);
    } on DioException catch (error) {
      throw Exception(_errorMessage(error));
    }
  }

  Future<Map<String, dynamic>> _saveSession(
    dynamic responseData,
  ) async {
    final data = Map<String, dynamic>.from(responseData);
    final token = data['token'] as String?;

    if (token == null || token.isEmpty) {
      throw Exception('Authentication response did not contain a token.');
    }

    await _storage.write(
      key: 'cf_token',
      value: token,
    );

    return data;
  }

  Future<void> logout() async {
    await _storage.delete(key: 'cf_token');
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

    return 'Something went wrong. Please try again.';
  }
}
