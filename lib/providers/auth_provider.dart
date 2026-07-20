import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
// import '../services/auth_service.dart'; // Real API service (commented out for now)
import '../services/mock_auth_service.dart'; // Mock service for testing without backend
import '../core/network/token_storage.dart';

/// Manages authentication state for the entire app.
///
/// This provider holds the current logged-in user, handles login/signup/logout,
/// and provides auto-login on app startup by reading the stored token.
///
/// Screens and widgets can listen to this provider to react to auth state changes
/// (e.g. show/hide UI elements, navigate on logout, etc.).
///
/// DEVELOPMENT NOTE: Currently using MockAuthService for testing without a backend.
/// Switch to the real AuthService once the backend API is running.
class AuthProvider extends ChangeNotifier {
  // final AuthService _authService = AuthService(); // Real API service
  final MockAuthService _authService = MockAuthService(); // Mock service for testing
  final TokenStorage _tokenStorage = TokenStorage();

  UserModel? _currentUser;
  bool _isLoading = false;

  /// The currently logged-in user, or null if not authenticated.
  UserModel? get currentUser => _currentUser;

  /// Whether an auth operation (login/signup/auto-login) is in progress.
  bool get isLoading => _isLoading;

  /// Whether the user is currently authenticated.
  /// Used by the router to decide between authenticated and public routes.
  bool get isAuthenticated => _currentUser != null;

  /// Logs in a user with email and password.
  ///
  /// On success: stores the token, sets [currentUser], and notifies listeners
  /// (which triggers the router to redirect to the home screen).
  ///
  /// On failure: throws an exception with a user-friendly error message.
  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = await _authService.login(email, password);

      // Store token and user info for auto-login on next app launch.
      await _tokenStorage.saveToken(user.token);
      await _tokenStorage.saveUserInfo({
        'id': user.id,
        'name': user.name,
        'email': user.email,
      });

      _currentUser = user;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow; // Let the UI layer handle showing the error message.
    }
  }

  /// Signs up a new user with name, email, and password.
  ///
  /// On success: stores the token, sets [currentUser], and notifies listeners.
  /// On failure: throws an exception with a user-friendly error message.
  Future<void> signup(String name, String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = await _authService.signup(name, email, password);

      // Store token and user info for auto-login.
      await _tokenStorage.saveToken(user.token);
      await _tokenStorage.saveUserInfo({
        'id': user.id,
        'name': user.name,
        'email': user.email,
      });

      _currentUser = user;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Attempts to automatically log in the user on app startup.
  ///
  /// Reads the stored token and user info from [TokenStorage].
  /// If present, sets [currentUser] without hitting the network.
  /// If not present, does nothing (user remains logged out).
  ///
  /// This should be called once when the app starts, before showing the main UI.
  Future<void> tryAutoLogin() async {
    _isLoading = true;
    notifyListeners();

    try {
      final token = await _tokenStorage.getToken();
      final userInfo = await _tokenStorage.getUserInfo();

      if (token != null && userInfo != null) {
        // Reconstruct the user model from stored data.
        _currentUser = UserModel(
          id: userInfo['id'] as String,
          name: userInfo['name'] as String,
          email: userInfo['email'] as String,
          token: token,
        );
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      // If auto-login fails for any reason (corrupted storage, etc.),
      // just clear everything and let the user log in manually.
      await _tokenStorage.clearAll();
      _currentUser = null;
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Logs out the current user.
  ///
  /// Clears the stored token and user info, sets [currentUser] to null,
  /// and notifies listeners (which triggers the router to redirect to login).
  Future<void> logout() async {
    await _tokenStorage.clearAll();
    _currentUser = null;
    notifyListeners();
  }
}
