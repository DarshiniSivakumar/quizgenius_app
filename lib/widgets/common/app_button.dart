import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// A reusable full-width primary action button.
///
/// Usage:
/// ```dart
/// AppButton(
///   label: 'Log in',
///   onPressed: _handleLogin,
/// )
///
/// // Loading state — shows spinner, disables tap:
/// AppButton(
///   label: 'Log in',
///   onPressed: _handleLogin,
///   isLoading: true,
/// )
/// ```
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  /// Text displayed inside the button.
  final String label;

  /// Callback fired when the button is tapped.
  /// When [isLoading] is true, the button is disabled and this is not called.
  /// Pass null to disable the button.
  final VoidCallback? onPressed;

  /// When true, replaces the label with a small circular spinner and
  /// disables interaction — prevents double-submits during network calls.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          elevation: 0,
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}
