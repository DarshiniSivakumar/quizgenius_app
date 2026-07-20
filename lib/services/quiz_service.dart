import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/question_model.dart';
import '../models/quiz_attempt_model.dart';

/// Handles all quiz-related API calls.
///
/// Responsibilities:
/// - Fetch the next question for a given subject/topic (adaptive selection)
/// - Submit an answer and receive immediate feedback + updated ability score
///
/// Error handling: same pattern as AuthService — catches DioException and
/// throws a readable Exception with a user-friendly message.
class QuizService {
  final Dio _dio = ApiClient().dio;

  /// Fetches the next question for the specified subject and topic.
  ///
  /// The backend's adaptive engine selects a question whose difficulty
  /// matches the user's current ability score for this topic.
  ///
  /// API endpoint: GET /quiz/next-question?subject=X&topic=Y
  ///
  /// Throws an [Exception] with a user-friendly message if the request fails.
  Future<QuestionModel> getNextQuestion(String subject, String topic) async {
    try {
      final response = await _dio.get(
        ApiConstants.nextQuestion,
        queryParameters: {
          'subject': subject,
          'topic': topic,
        },
      );

      // API returns the question object directly in the response body.
      return QuestionModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      // Network error, timeout, or server error.
      if (e.response != null) {
        // Server responded with an error status code.
        final message = e.response?.data['message'] ?? 'Failed to load question';
        throw Exception(message);
      } else {
        // Network error (no internet, timeout, etc.)
        throw Exception('Network error. Please check your connection.');
      }
    } catch (e) {
      // Unexpected error (e.g. JSON parse failure).
      throw Exception('An unexpected error occurred: $e');
    }
  }

  /// Submits the user's answer for the current question.
  ///
  /// Returns a [QuizAttemptModel] containing:
  /// - Whether the answer was correct
  /// - The correct option index (revealed after submission)
  /// - Updated ability score and mastery tier for this topic
  ///
  /// API endpoint: POST /quiz/submit-answer
  /// Body: { questionId, selectedOptionIndex, timeTakenSeconds }
  ///
  /// Throws an [Exception] with a user-friendly message if the request fails.
  Future<QuizAttemptModel> submitAnswer(
    String questionId,
    int selectedOptionIndex,
    double timeTakenSeconds,
  ) async {
    try {
      final response = await _dio.post(
        ApiConstants.submitAnswer,
        data: {
          'questionId': questionId,
          'selectedOptionIndex': selectedOptionIndex,
          'timeTakenSeconds': timeTakenSeconds,
        },
      );

      // API returns the attempt result directly in the response body.
      return QuizAttemptModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      // Network error, timeout, or server error.
      if (e.response != null) {
        // Server responded with an error status code.
        final message = e.response?.data['message'] ?? 'Failed to submit answer';
        throw Exception(message);
      } else {
        // Network error (no internet, timeout, etc.)
        throw Exception('Network error. Please check your connection.');
      }
    } catch (e) {
      // Unexpected error (e.g. JSON parse failure).
      throw Exception('An unexpected error occurred: $e');
    }
  }
}
