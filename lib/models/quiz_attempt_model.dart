/// Represents the result of submitting an answer to a quiz question.
///
/// This matches the API contract's submit-answer response shape.
/// Contains immediate feedback (correct/incorrect), the correct answer index,
/// and the updated ability score and mastery tier for that topic.
class QuizAttemptModel {
  /// Whether the user's selected answer was correct.
  final bool isCorrect;

  /// The index (0-based) of the correct option in the question's options list.
  /// This is revealed only after submission — never sent with the question itself.
  final int correctOptionIndex;

  /// The user's updated ability score for this topic after this answer.
  /// Uses an Elo-style rating system — higher score = stronger performance.
  final double updatedAbilityScore;

  /// The user's updated mastery tier for this topic: "weak", "moderate", or "strong".
  /// Calculated relative to the user's own average, not a universal cutoff.
  final String updatedTier;

  QuizAttemptModel({
    required this.isCorrect,
    required this.correctOptionIndex,
    required this.updatedAbilityScore,
    required this.updatedTier,
  });

  /// Creates a QuizAttemptModel from the API's submit-answer JSON response.
  ///
  /// Example API response shape:
  /// ```json
  /// {
  ///   "isCorrect": true,
  ///   "correctOptionIndex": 2,
  ///   "updatedAbilityScore": 1520.5,
  ///   "updatedTier": "strong"
  /// }
  /// ```
  factory QuizAttemptModel.fromJson(Map<String, dynamic> json) {
    return QuizAttemptModel(
      isCorrect: json['isCorrect'] as bool,
      correctOptionIndex: json['correctOptionIndex'] as int,
      updatedAbilityScore: (json['updatedAbilityScore'] as num).toDouble(),
      updatedTier: json['updatedTier'] as String,
    );
  }

  /// Converts this model back to JSON (useful for debugging/logging).
  Map<String, dynamic> toJson() {
    return {
      'isCorrect': isCorrect,
      'correctOptionIndex': correctOptionIndex,
      'updatedAbilityScore': updatedAbilityScore,
      'updatedTier': updatedTier,
    };
  }

  @override
  String toString() {
    return 'QuizAttemptModel(isCorrect: $isCorrect, correctOption: $correctOptionIndex, score: $updatedAbilityScore, tier: $updatedTier)';
  }
}
