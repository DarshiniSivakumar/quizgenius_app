import 'package:flutter/foundation.dart';
import '../models/question_model.dart';
import '../models/quiz_attempt_model.dart';
import '../services/quiz_service.dart';

/// Manages quiz state for the entire app.
///
/// This provider holds the current question being shown, tracks the user's
/// selected answer option, and maintains session counters (questions answered,
/// correct count) for end-of-quiz summary.
///
/// Screens and widgets can listen to this provider to react to state changes
/// (e.g. show loading spinner while fetching next question, enable/disable submit button).
class QuizProvider extends ChangeNotifier {
  final QuizService _quizService = QuizService();

  QuestionModel? _currentQuestion;
  int? _selectedOptionIndex;
  bool _isLoading = false;
  int _questionsAnswered = 0;
  int _correctCount = 0;

  /// The current question being displayed to the user, or null if no quiz is active.
  QuestionModel? get currentQuestion => _currentQuestion;

  /// The index (0-based) of the option the user selected, or null if not selected yet.
  int? get selectedOptionIndex => _selectedOptionIndex;

  /// Whether a network operation (loading question or submitting answer) is in progress.
  bool get isLoading => _isLoading;

  /// Total number of questions answered in the current quiz session.
  int get questionsAnswered => _questionsAnswered;

  /// Number of questions answered correctly in the current quiz session.
  int get correctCount => _correctCount;

  /// Accuracy percentage for the current session (0-100).
  /// Returns 0 if no questions have been answered yet.
  double get accuracyPercentage {
    if (_questionsAnswered == 0) return 0;
    return (_correctCount / _questionsAnswered) * 100;
  }

  /// Loads the next question for the specified subject and topic.
  ///
  /// The backend's adaptive engine selects a question whose difficulty
  /// matches the user's current ability score for this topic.
  ///
  /// Resets [selectedOptionIndex] to null so the UI starts fresh for the new question.
  ///
  /// On success: sets [currentQuestion] and notifies listeners.
  /// On failure: throws an exception with a user-friendly error message.
  Future<void> loadNextQuestion(String subject, String topic) async {
    _isLoading = true;
    _selectedOptionIndex = null; // Reset selection for new question
    notifyListeners();

    try {
      final question = await _quizService.getNextQuestion(subject, topic);
      _currentQuestion = question;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow; // Let the UI layer handle showing the error message.
    }
  }

  /// Sets the selected option index (called when user taps an answer option).
  ///
  /// Does not submit the answer yet — that happens when the user taps the submit button.
  void selectOption(int index) {
    _selectedOptionIndex = index;
    notifyListeners();
  }

  /// Submits the current answer to the backend.
  ///
  /// Requires [currentQuestion] and [selectedOptionIndex] to be set.
  /// Increments [questionsAnswered] and [correctCount] (if correct).
  ///
  /// Returns a [QuizAttemptModel] containing immediate feedback and updated ability score,
  /// so the UI can show correct/incorrect state and trigger mascot reactions.
  ///
  /// Does NOT automatically load the next question — the UI should decide when to do that
  /// (e.g. after showing feedback for 2 seconds).
  ///
  /// Throws an exception if submission fails or if current state is invalid.
  Future<QuizAttemptModel> submitCurrentAnswer(double timeTaken) async {
    if (_currentQuestion == null) {
      throw Exception('No question loaded');
    }
    if (_selectedOptionIndex == null) {
      throw Exception('No option selected');
    }

    _isLoading = true;
    notifyListeners();

    try {
      final result = await _quizService.submitAnswer(
        _currentQuestion!.id,
        _selectedOptionIndex!,
        timeTaken,
      );

      // Update session counters
      _questionsAnswered++;
      if (result.isCorrect) {
        _correctCount++;
      }

      _isLoading = false;
      notifyListeners();

      return result;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow; // Let the UI layer handle showing the error message.
    }
  }

  /// Resets the quiz session counters.
  ///
  /// Called at the start of a new quiz session or when the user switches topics.
  /// Does NOT clear [currentQuestion] — the UI should call [loadNextQuestion] after this.
  void resetSession() {
    _questionsAnswered = 0;
    _correctCount = 0;
    _selectedOptionIndex = null;
    _currentQuestion = null;
    notifyListeners();
  }
}
