/// API endpoint constants for QuizGenius AI.
///
/// Base URL uses 10.0.2.2 instead of localhost — this is required when
/// running a local backend and testing on the Android emulator, which
/// maps 10.0.2.2 to the host machine's loopback address (127.0.0.1).
class ApiConstants {
  ApiConstants._(); // prevent instantiation

  // ------------------------------------------------------------------ //
  //  Base URL
  // ------------------------------------------------------------------ //

  /// Change the port to match your local backend server.
  static const String baseUrl = 'http://10.0.2.2:3000/api';

  // ------------------------------------------------------------------ //
  //  Auth endpoints
  // ------------------------------------------------------------------ //

  static const String login = '/auth/login';
  static const String signup = '/auth/signup';

  // ------------------------------------------------------------------ //
  //  User / profile endpoints
  // ------------------------------------------------------------------ //

  static const String profile = '/users/profile';

  // ------------------------------------------------------------------ //
  //  Quiz endpoints
  // ------------------------------------------------------------------ //

  /// GET  — fetch the next question for a topic (adaptive selection).
  static const String nextQuestion = '/quiz/next-question';

  /// POST — submit an answer; returns updated ability score + feedback.
  static const String submitAnswer = '/quiz/submit-answer';

  // ------------------------------------------------------------------ //
  //  Material upload endpoints (PDF → quiz generation)
  // ------------------------------------------------------------------ //

  /// POST — upload PDF material; returns material_id for status polling.
  static const String uploadMaterial = '/materials/upload';

  /// GET  — check material processing status (ready/processing/failed).
  static const String materialStatus = '/materials';

  /// GET  — fetch generated questions from uploaded material.
  static const String materialQuestions = '/materials';

  // ------------------------------------------------------------------ //
  //  Performance / analytics endpoints
  // ------------------------------------------------------------------ //

  /// GET — per-topic ability scores, mastery tiers, accuracy history.
  static const String performance = '/analytics/performance';

  // ------------------------------------------------------------------ //
  //  Revision schedule endpoint
  // ------------------------------------------------------------------ //

  /// GET — spaced-repetition schedule (topics + due dates).
  static const String revisionSchedule = '/revision/schedule';
}
