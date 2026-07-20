import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// A simple centered loading spinner.
///
/// Drop this into any screen while waiting on a network call:
/// ```dart
/// isLoading ? const LoadingIndicator() : MyContentWidget()
/// ```
class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
      ),
    );
  }
}
