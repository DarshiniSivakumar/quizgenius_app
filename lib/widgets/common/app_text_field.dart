import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// A reusable styled text input that wraps [TextFormField].
///
/// Usage:
/// ```dart
/// AppTextField(
///   label: 'Email',
///   controller: _emailController,
///   keyboardType: TextInputType.emailAddress,
///   validator: (v) => v!.isEmpty ? 'Email is required' : null,
/// )
///
/// // Password field:
/// AppTextField(
///   label: 'Password',
///   controller: _passwordController,
///   obscureText: true,
///   validator: (v) => v!.length < 6 ? 'Minimum 6 characters' : null,
/// )
/// ```
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.obscureText = false,
    this.validator,
    this.keyboardType,
  });

  /// Floating label shown inside the input border.
  final String label;

  /// Controller that holds and manages the field's text value.
  final TextEditingController controller;

  /// Set to true for password fields — hides the entered text.
  final bool obscureText;

  /// Optional validation function. Return an error string to show it in
  /// [AppColors.error] below the field, or null when the value is valid.
  final String? Function(String?)? validator;

  /// Keyboard type shown when the field gains focus (email, number, etc.).
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      validator: validator,
      keyboardType: keyboardType,
      style: const TextStyle(
        fontSize: 16,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          fontSize: 16,
          color: AppColors.textSecondary,
        ),
        // Error text styling
        errorStyle: const TextStyle(
          fontSize: 13,
          color: AppColors.error,
        ),
        // Border styles — consistent 8px radius across all states
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: Color(0xFFD0D5DD), // light grey border
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: AppColors.error,
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: AppColors.error,
            width: 1.5,
          ),
        ),
        // Inner padding — 8px spacing scale
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }
}
