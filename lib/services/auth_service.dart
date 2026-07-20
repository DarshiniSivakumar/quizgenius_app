import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../core/constants/api_constants.dart';
import '../models/user_model.dart';

/// Handles authentication API calls: login and signup.
///
/// Throws [Exception] with user-friendly messages on failure — catch these
/// in the UI layer and show them to the user in a SnackBar or error dialog.
class AuthService {
  final Dio _dio = ApiClient().dio;

  /// Logs in a user with email and password.
  ///
  /// On success: returns a [UserModel] with the user's details and JWT token.
  /// On failure: throws an [Exception] with a clear message.
  ///
  /// Example usage:
  /// ```dart
  /// try {
  ///   final user = await AuthService().login('user@example.com', 'password123');
  ///   print('Logged in as ${user.name}');
  /// } catch (e) {
  ///   print('Login failed: $e');
  /// }
  /// ```
  Future<UserModel> login(String email, String password) async {
    try {
      final response = await _dio.post(
        ApiConstants.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      // Backend is expected to return 200 with user data + token on success.
      if (response.statusCode == 200 && response.data != null) {
        return UserModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception('Unexpected response from server');
      }
    } on DioException catch (e) {
      // Convert DioException into user-friendly error messages.
      throw Exception(_handleDioError(e, 'login'));
    } catch (e) {
      // Catch any other unexpected errors (e.g. JSON parsing failure).
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  /// Signs up a new user with name, email, and password.
  ///
  /// On success: returns a [UserModel] with the new user's details and JWT token.
  /// On failure: throws an [Exception] with a clear message.
  ///
  /// Example usage:
  /// ```dart
  /// try {
  ///   final user = await AuthService().signup('John Doe', 'john@example.com', 'password123');
  ///   print('Account created for ${user.name}');
  /// } catch (e) {
  ///   print('Signup failed: $e');
  /// }
  /// ```
  Future<UserModel> signup(String name, String email, String password) async {
    try {
      final response = await _dio.post(
        ApiConstants.signup,
        data: {
          'name': name,
          'email': email,
          'password': password,
        },
      );

      // Backend is expected to return 201 (Created) or 200 with user data + token.
      if ((response.statusCode == 200 || response.statusCode == 201) &&
          response.data != null) {
        return UserModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception('Unexpected response from server');
      }
    } on DioException catch (e) {
      // Convert DioException into user-friendly error messages.
      throw Exception(_handleDioError(e, 'signup'));
    } catch (e) {
      // Catch any other unexpected errors.
      throw Exception('Signup failed: ${e.toString()}');
    }
  }

  /// Converts a [DioException] into a user-friendly error message.
  ///
  /// Maps common HTTP status codes and network errors to readable strings
  /// that can be shown in the UI.
  String _handleDioError(DioException error, String action) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timed out. Please check your internet connection.';

      case DioExceptionType.connectionError:
        return 'Could not connect to server. Please check your internet connection.';

      case DioExceptionType.badResponse:
        // Server returned an error response (4xx or 5xx status code).
        final statusCode = error.response?.statusCode;
        final message = error.response?.data?['message'];

        if (statusCode == 401) {
          return action == 'login'
              ? 'Invalid email or password'
              : 'Authentication failed';
        } else if (statusCode == 400) {
          // Backend should return a "message" field explaining what went wrong.
          return message ?? 'Invalid input. Please check your details.';
        } else if (statusCode == 409) {
          return 'An account with this email already exists';
        } else if (statusCode == 500) {
          return 'Server error. Please try again later.';
        } else {
          return message ?? 'Something went wrong. Please try again.';
        }

      case DioExceptionType.cancel:
        return 'Request was cancelled';

      default:
        return 'Network error. Please try again.';
    }
  }
}
