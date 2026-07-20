import '../models/user_model.dart';

/// Mock authentication service for testing UI without a backend.
///
/// Simulates login/signup with hardcoded credentials and fake JWT tokens.
/// Replace this with the real AuthService once the backend is running.
class MockAuthService {
  // Simulated delay to mimic network request
  static const _networkDelay = Duration(milliseconds: 800);

  // Fake user database (in-memory)
  final Map<String, Map<String, String>> _users = {
    'test@example.com': {
      'name': 'Test User',
      'email': 'test@example.com',
      'password': 'password123',
    },
  };

  /// Simulates a login request.
  ///
  /// Accepts any email/password for demo purposes, or use:
  /// - Email: test@example.com
  /// - Password: password123
  Future<UserModel> login(String email, String password) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // For demo: accept any non-empty credentials
    if (email.isEmpty || password.isEmpty) {
      throw Exception('Email and password are required');
    }

    // Check if user exists in our fake database
    if (_users.containsKey(email)) {
      final user = _users[email]!;
      if (user['password'] != password) {
        throw Exception('Invalid email or password');
      }
      // Return the existing user
      return UserModel(
        id: 'user_${email.hashCode}',
        name: user['name']!,
        email: user['email']!,
        token: 'mock_jwt_token_${DateTime.now().millisecondsSinceEpoch}',
      );
    }

    // For any other email, create a demo user
    return UserModel(
      id: 'user_${email.hashCode}',
      name: email.split('@')[0], // Use email prefix as name
      email: email,
      token: 'mock_jwt_token_${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  /// Simulates a signup request.
  ///
  /// Accepts any name/email/password and creates a fake user.
  Future<UserModel> signup(String name, String email, String password) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Validation
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      throw Exception('All fields are required');
    }

    if (!email.contains('@')) {
      throw Exception('Invalid email format');
    }

    if (password.length < 6) {
      throw Exception('Password must be at least 6 characters');
    }

    // Check if user already exists
    if (_users.containsKey(email)) {
      throw Exception('User already exists');
    }

    // Store the new user
    _users[email] = {
      'name': name,
      'email': email,
      'password': password,
    };

    // Return the newly created user
    return UserModel(
      id: 'user_${email.hashCode}',
      name: name,
      email: email,
      token: 'mock_jwt_token_${DateTime.now().millisecondsSinceEpoch}',
    );
  }
}
