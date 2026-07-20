import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

/// Subject data model for general subjects
class Subject {
  final String name;
  final String category; // "general", "gate_cse", etc.
  final List<Topic> topics;

  Subject({
    required this.name,
    this.category = 'general',
    required this.topics,
  });
}

/// Topic data model
class Topic {
  final String name;
  final String tier; // "not_started", "weak", "moderate", "strong"
  final String? category; // For GATE topics: "Algorithms", "Data Structures", etc.
  final List<String>? subtopics; // Subtopics for expandable topics

  Topic({
    required this.name,
    this.tier = 'not_started',
    this.category,
    this.subtopics,
  });

  Color get tierColor {
    switch (tier) {
      case 'weak':
        return AppColors.weak;
      case 'moderate':
        return AppColors.moderate;
      case 'strong':
        return AppColors.strong;
      default:
        return Colors.grey; // not_started
    }
  }

  String get tierLabel {
    switch (tier) {
      case 'weak':
        return 'Needs practice';
      case 'moderate':
        return 'Getting there';
      case 'strong':
        return 'Mastered';
      default:
        return 'Not started';
    }
  }

  bool get isNotStarted => tier == 'not_started';
}

/// GATE branch data model
class GateBranch {
  final String id;
  final String name;
  final List<Topic> topics;

  GateBranch({
    required this.id,
    required this.name,
    required this.topics,
  });
}
