import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';

import 'models/resume_analysis_model.dart';

class ResumeRepository {
  final Dio _dio;

  ResumeRepository(this._dio);

  Future<String> uploadResume(PlatformFile file) async {
    if (file.size > 5 * 1024 * 1024) {
      throw Exception('Resume PDF must be 5 MB or smaller.');
    }

    if (file.extension?.toLowerCase() != 'pdf') {
      throw Exception('Please select a PDF file.');
    }

    final MultipartFile multipartFile;

    if (file.bytes != null) {
      multipartFile = MultipartFile.fromBytes(
        file.bytes!,
        filename: file.name,
      );
    } else if (file.path != null) {
      multipartFile = await MultipartFile.fromFile(
        file.path!,
        filename: file.name,
      );
    } else {
      throw Exception('Unable to read the selected PDF.');
    }

    try {
      final response = await _dio.post(
        '/ai/resume-upload',
        data: FormData.fromMap({
          'resume': multipartFile,
        }),
        options: Options(
          contentType: 'multipart/form-data',
        ),
      );

      final data = response.data as Map<String, dynamic>;
      return data['resumeText'] as String;
    } on DioException catch (error) {
      throw Exception(_errorMessage(error));
    } on FormatException {
      throw Exception('Invalid response received from the server.');
    }
  }

  Future<ResumeAnalysisModel> analyzeResume({
    required String resumeText,
    required String jobDescription,
    required String jobTitle,
  }) async {
    try {
      final response = await _dio.post(
        '/ai/resume-analysis',
        data: {
          'resumeText': resumeText,
          'jobDescription': jobDescription,
          'jobTitle': jobTitle,
        },
      );

      return ResumeAnalysisModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (error) {
      throw Exception(_errorMessage(error));
    }
  }

  Future<List<ResumeAnalysisModel>> getAnalyses() async {
    try {
      final response = await _dio.get('/ai/analyses');

      return (response.data as List)
          .map(
            (item) => ResumeAnalysisModel.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList();
    } on DioException catch (error) {
      throw Exception(_errorMessage(error));
    }
  }

  String _errorMessage(DioException error) {
    final data = error.response?.data;

    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }

    return error.message ?? 'Something went wrong. Please try again.';
  }
}
