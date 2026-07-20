import 'package:flutter/material.dart';

/// App-wide color palette for QuizGenius AI.
///
/// Design System V2 - Typeform-inspired warm palette with serif headlines
/// 
/// Fonts:
/// - Headlines/hero: Playfair Display (serif)
/// - Body/buttons/forms: Inter (sans-serif)
/// 
/// Updated: Warm background, near-black buttons, purple accent
class AppColors {
  AppColors._(); // prevent instantiation

  // ------------------------------------------------------------------ //
  //  Design System V2 Colors
  // ------------------------------------------------------------------ //

  /// Warm off-white background (replaces old cool gray)
  static const Color background = Color(0xFFF7F4EF);

  /// Near-black for headlines and body text
  static const Color textPrimary = Color(0xFF1A1A1A);

  /// Gray for subtext and captions
  static const Color textSecondary = Color(0xFF5C5C5C);

  /// Purple accent - eyebrow labels, links, focus states
  static const Color accent = Color(0xFF7B5CFA);

  /// Near-black button fill (replaces old blue primary)
  static const Color buttonFill = Color(0xFF1A1A1A);

  /// White text on dark buttons
  static const Color buttonText = Color(0xFFFFFFFF);

  /// White cards for contrast against warm background
  static const Color cardBackground = Color(0xFFFFFFFF);

  // ------------------------------------------------------------------ //
  //  Functional colors (unchanged - meanings must stay recognizable)
  // ------------------------------------------------------------------ //

  /// Weak mastery tier / error state
  static const Color weak = Color(0xFFD64545); // Red
  static const Color error = Color(0xFFD64545);

  /// Moderate mastery tier
  static const Color moderate = Color(0xFFE2A93B); // Amber

  /// Strong mastery tier / success state
  static const Color strong = Color(0xFF3BA55D); // Green
  static const Color success = Color(0xFF3BA55D);

  // ------------------------------------------------------------------ //
  //  Legacy aliases for backwards compatibility
  // ------------------------------------------------------------------ //

  /// Alias for buttonFill (old primary color reference)
  static const Color primary = buttonFill;

  /// Darker version for pressed states
  static const Color primaryDark = Color(0xFF0A0A0A);
}
