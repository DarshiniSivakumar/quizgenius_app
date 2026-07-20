import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import 'token_storage.dart';

/// Central HTTP client for QuizGenius AI API requests.
///
/// Wraps a single [Dio] instance with base URL and timeout configuration.
/// All API services should use this client rather than creating their own
/// Dio instances, to ensure consistent configuration and interceptor logic.
class ApiClient {
  /// Singleton instance — only one HTTP client needed for the whole app.
  static final ApiClient _instance = ApiClient._internal();

  /// The underlying Dio instance — exposed so services can call
  /// `ApiClient().dio.post(...)`, `ApiClient().dio.get(...)`, etc.
  late final Dio dio;

  final TokenStorage _tokenStorage = TokenStorage();

  /// Callback invoked when the API returns 401 Unauthorized.
  /// Set this to AuthProvider's logout method from main.dart.
  Function()? onUnauthorized;

  /// Private constructor for singleton pattern.
  ApiClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        // 10 second timeout for both connect and receive — mobile networks
        // can be slow, but we don't want the app to hang forever either.
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // JWT auth interceptor — attaches the token to every request.
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Read the token from storage and attach it to the request header.
          final token = await _tokenStorage.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          // If the server returns 401 Unauthorized, the token is invalid/expired.
          // Log the user out and let the router redirect to login.
          if (error.response?.statusCode == 401) {
            if (onUnauthorized != null) {
              onUnauthorized!();
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  /// Factory constructor returns the singleton instance.
  factory ApiClient() => _instance;
}

