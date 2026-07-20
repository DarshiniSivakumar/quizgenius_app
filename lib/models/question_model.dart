/// Represents a quiz question received from the API.
///
/// Matches the API contract's question shape exactly.
/// Note: `correctOptionIndex` is deliberately NOT included here because
/// the API never sends it before an answer is submitted — the correct answer
/// is only revealed in the submit-answer response.
class QuestionModel {
  /// Unique identifier for this question (UUID format).
  final String id;

  /// Subject this question belongs to (e.g. "Physics", "Math").
  final String subject;

  /// Specific topic within the subject (e.g. "Newton's Laws", "Algebra").
  final String topic;

  /// The question text shown to the user.
  final String text;

  /// List of answer options (typically 4 choices).
  /// The user selects one by index (0-based).
  final List<String> options;

  /// Difficulty rating of this question (1.0 = easiest, higher = harder).
  /// Used by the adaptive engine to match questions to user ability.
  final double difficulty;

  QuestionModel({
    required this.id,
    required this.subject,
    required this.topic,
    required this.text,
    required this.options,
    required this.difficulty,
  });

  /// Creates a QuestionModel from the API's JSON response.
  ///
  /// Example API response shape:
  /// ```json
  /// {
  ///   "id": "uuid-string",
  ///   "subject": "Physics",
  ///   "topic": "Newton's Laws",
  ///   "text": "What is Newton's first law?",
  ///   "options": ["Option A", "Option B", "Option C", "Option D"],
  ///   "difficulty": 1.5
  /// }
  /// ```
  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'] as String,
      subject: json['subject'] as String,
      topic: json['topic'] as String,
      text: json['text'] as String,
      options: (json['options'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      difficulty: (json['difficulty'] as num).toDouble(),
    );
  }

  /// Converts this model back to JSON (useful for debugging/logging).
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subject': subject,
      'topic': topic,
      'text': text,
      'options': options,
      'difficulty': difficulty,
    };
  }

  @override
  String toString() {
    return 'QuestionModel(id: $id, subject: $subject, topic: $topic, difficulty: $difficulty)';
  }
}
