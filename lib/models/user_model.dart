/// Represents a logged-in user in QuizGenius AI.
///
/// This model is returned by the backend after successful login or signup,
/// and includes the JWT token used for authenticated API requests.
class UserModel {
  /// Unique user identifier from the backend.
  final String id;

  /// User's display name.
  final String name;

  /// User's email address (also used for login).
  final String email;

  /// JWT token returned by the backend on login/signup.
  /// Used for authenticating subsequent API requests.
  final String token;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.token,
  });

  /// Creates a [UserModel] from the backend's JSON response.
  ///
  /// Expected backend response format:
  /// ```json
  /// {
  ///   "id": "user-uuid",
  ///   "name": "John Doe",
  ///   "email": "john@example.com",
  ///   "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  /// }
  /// ```
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      token: json['token'] as String,
    );
  }

  /// Converts this [UserModel] to JSON format.
  ///
  /// Used for storing the user in local storage (Day 3) or
  /// passing user data between app components.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'token': token,
    };
  }

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, email: $email, token: ${token.substring(0, 20)}...)';
  }
}
