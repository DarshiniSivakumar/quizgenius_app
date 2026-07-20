import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/quiz_provider.dart';
import 'routes/app_router.dart';
import 'core/network/api_client.dart';
import 'widgets/common/loading_indicator.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => QuizProvider(),
        ),
      ],
      child: const AppContent(),
    );
  }
}

class AppContent extends StatefulWidget {
  const AppContent({super.key});

  @override
  State<AppContent> createState() => _AppContentState();
}

class _AppContentState extends State<AppContent> {
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  /// Initializes the app on startup:
  /// 1. Sets up the 401 handler in ApiClient
  /// 2. Attempts auto-login to check if user has a stored token
  Future<void> _initializeApp() async {
    // Wait for the first frame to finish building before accessing the provider
    await Future.delayed(Duration.zero);
    
    if (!mounted) return;
    
    final authProvider = context.read<AuthProvider>();

    // Connect ApiClient's 401 handler to AuthProvider's logout
    ApiClient().onUnauthorized = () {
      authProvider.logout();
    };

    // Try to auto-login from stored token
    await authProvider.tryAutoLogin();

    if (mounted) {
      setState(() {
        _isInitialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show loading screen while checking for stored auth token
    if (!_isInitialized) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: const Color(0xFFF7F8FA),
          body: const LoadingIndicator(),
        ),
      );
    }

    final authProvider = context.watch<AuthProvider>();

    return MaterialApp.router(
      title: 'QuizGenius AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3B5EDB),
        ),
      ),
      routerConfig: AppRouter(authProvider).router,
    );
  }
}
