import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';

/// Handles all PDF material upload and question generation API calls.
///
/// Responsibilities:
/// - Upload PDF files for quiz generation
/// - Poll material processing status
/// - Fetch generated questions once ready
class MaterialService {
  final Dio _dio = ApiClient().dio;

  /// Uploads a PDF file and triggers question generation.
  ///
  /// Returns the material ID for status polling.
  ///
  /// API endpoint: POST /materials/upload (multipart/form-data)
  /// Response (202): { "material_id": "uuid", "status": "processing" }
  Future<String> uploadPdf({
    required PlatformFile file,
    required String subject,
    required String topic,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          file.bytes!,
          filename: file.name,
        ),
        'subject': subject,
        'topic': topic,
      });

      final response = await _dio.post(
        ApiConstants.uploadMaterial,
        data: formData,
      );

      return response.data['material_id'] as String;
    } on DioException catch (e) {
      if (e.response != null) {
        final message =
            e.response?.data['message'] ?? 'Failed to upload material';
        throw Exception(message);
      } else {
        throw Exception('Network error. Please check your connection.');
      }
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  /// Checks the processing status of an uploaded material.
  ///
  /// API endpoint: GET /materials/:materialId/status
  /// Response (200): { "material_id": "uuid", "status": "ready|processing|failed", "question_count": 12 }
  Future<Map<String, dynamic>> getMaterialStatus(String materialId) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.materialStatus}/$materialId/status',
      );

      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      if (e.response != null) {
        final message =
            e.response?.data['message'] ?? 'Failed to check status';
        throw Exception(message);
      } else {
        throw Exception('Network error. Please check your connection.');
      }
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  /// Fetches the generated questions for a material once it's ready.
  ///
  /// API endpoint: GET /materials/:materialId/questions
  /// Response (200): [ { question object }, ... ]
  Future<List<Map<String, dynamic>>> getGeneratedQuestions(
      String materialId) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.materialQuestions}/$materialId/questions',
      );

      return (response.data as List<dynamic>)
          .map((e) => e as Map<String, dynamic>)
          .toList();
    } on DioException catch (e) {
      if (e.response != null) {
        final message =
            e.response?.data['message'] ?? 'Failed to fetch questions';
        throw Exception(message);
      } else {
        throw Exception('Network error. Please check your connection.');
      }
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }
}
