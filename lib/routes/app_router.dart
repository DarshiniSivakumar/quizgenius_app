import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/landing/landing_screen.dart';
import '../screens/home/welcome_screen.dart';
import '../screens/exams/exam_selector_screen.dart';
import '../screens/subject/subject_selection_screen.dart';
import '../screens/subject/upload_material_screen.dart';
import '../screens/subject/gate_topic_wise_screen.dart';
import '../screens/subject/topic_detail_screen.dart';
import '../screens/quiz/quiz_screen.dart';
import '../screens/quiz/result_screen.dart';
import '../screens/common/coming_soon_screen.dart';

/// Configures routing for QuizGenius AI with authentication guards.
///
/// Routes:
/// - `/` - Landing page (public, shown to logged-out users)
/// - `/login` - Login screen (public)
/// - `/signup` - Signup screen (public)
/// - `/welcome` - Welcome screen (protected, post-login landing)
/// - `/exams` - Exam selector with 10 tabs (protected)
/// - `/subjects` - Subject & topic selection screen (protected, accessed from menu)
/// - `/topic-detail` - Topic detail screen showing subtopics (protected)
/// - `/upload-material` - PDF upload screen (protected)
/// - `/gate-topic-wise` - GATE topic-wise screen with query params: branchId, branchName (protected)
/// - `/coming-soon` - Coming soon placeholder with query param: title (protected)
/// - `/quiz` - Quiz screen with query params: subject, topic, materialId (protected)
///
/// Auth guards:
/// - If not authenticated → redirect to `/` (landing page)
/// - If authenticated and trying to access `/`, `/login`, or `/signup` → redirect to `/welcome`
///
/// The router listens to [AuthProvider] changes so login/logout immediately
/// triggers navigation without manual routing calls.
class AppRouter {
  final AuthProvider authProvider;

  AppRouter(this.authProvider);

  late final GoRouter router = GoRouter(
    debugLogDiagnostics: true,
    // Listen to auth state changes to trigger redirects automatically.
    refreshListenable: authProvider,
    initialLocation: '/',
    redirect: (context, state) {
      final isAuthenticated = authProvider.isAuthenticated;
      final isOnLanding = state.matchedLocation == '/';
      final isLoggingIn = state.matchedLocation == '/login';
      final isSigningUp = state.matchedLocation == '/signup';

      // If not authenticated and trying to access a protected route,
      // redirect to landing page.
      if (!isAuthenticated && !isOnLanding && !isLoggingIn && !isSigningUp) {
        return '/';
      }

      // If authenticated and trying to access landing/login/signup,
      // redirect to welcome screen.
      if (isAuthenticated && (isOnLanding || isLoggingIn || isSigningUp)) {
        return '/welcome';
      }

      // No redirect needed.
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        name: 'landing',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const LandingScreen(),
        ),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const SignupScreen(),
        ),
      ),
      GoRoute(
        path: '/welcome',
        name: 'welcome',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const WelcomeScreen(),
        ),
      ),
      GoRoute(
        path: '/exams',
        name: 'exams',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const ExamSelectorScreen(),
        ),
      ),
      GoRoute(
        path: '/subjects',
        name: 'subjects',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const SubjectSelectionScreen(),
        ),
      ),
      GoRoute(
        path: '/topic-detail',
        name: 'topic-detail',
        pageBuilder: (context, state) {
          final topicName = state.uri.queryParameters['topic'] ?? 'Topic';
          final category = state.uri.queryParameters['category'] ?? 'Category';
          final subject = state.uri.queryParameters['subject'] ?? 'Subject';
          final subtopicsParam = state.uri.queryParameters['subtopics'] ?? '';
          final subtopics = subtopicsParam.isNotEmpty 
              ? subtopicsParam.split('|') 
              : <String>[];
          
          return MaterialPage(
            key: state.pageKey,
            child: TopicDetailScreen(
              topicName: topicName,
              category: category,
              subject: subject,
              subtopics: subtopics,
            ),
          );
        },
      ),
      GoRoute(
        path: '/upload-material',
        name: 'upload-material',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const UploadMaterialScreen(),
        ),
      ),
      GoRoute(
        path: '/gate-topic-wise',
        name: 'gate-topic-wise',
        pageBuilder: (context, state) {
          final branchId = state.uri.queryParameters['branchId'] ?? 'CSE';
          final branchName = state.uri.queryParameters['branchName'] ?? 'Computer Science and Engineering';
          // In a real app, topics would be fetched from a service
          // For now, return empty list - will be handled by SubjectSelectionScreen passing data
          return MaterialPage(
            key: state.pageKey,
            child: GateTopicWiseScreen(
              branchId: branchId,
              branchName: branchName,
              topics: const [], // Will be passed via extra in navigation
            ),
          );
        },
      ),
      GoRoute(
        path: '/coming-soon',
        name: 'coming-soon',
        pageBuilder: (context, state) {
          final title = state.uri.queryParameters['title'] ?? 'Feature';
          final subtitle = state.uri.queryParameters['subtitle'];
          return MaterialPage(
            key: state.pageKey,
            child: ComingSoonScreen(
              title: title,
              subtitle: subtitle,
            ),
          );
        },
      ),
      GoRoute(
        path: '/quiz',
        name: 'quiz',
        pageBuilder: (context, state) {
          final subject = state.uri.queryParameters['subject'] ?? 'Unknown';
          final topic = state.uri.queryParameters['topic'] ?? 'Unknown';
          final materialId = state.uri.queryParameters['materialId'];
          return MaterialPage(
            key: state.pageKey,
            child: QuizScreen(
              subject: subject,
              topic: topic,
              materialId: materialId,
            ),
          );
        },
      ),
      GoRoute(
        path: '/quiz-result',
        name: 'quiz-result',
        pageBuilder: (context, state) {
          final subject = state.uri.queryParameters['subject'] ?? 'Unknown';
          final topic = state.uri.queryParameters['topic'] ?? 'Unknown';
          return MaterialPage(
            key: state.pageKey,
            child: ResultScreen(subject: subject, topic: topic),
          );
        },
      ),
    ],
    // Error page shown when navigating to a non-existent route.
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri}'),
      ),
    ),
  );
}
