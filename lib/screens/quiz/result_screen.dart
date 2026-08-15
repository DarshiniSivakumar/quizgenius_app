import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../providers/quiz_provider.dart';

/// Minimal end-of-quiz summary screen.
///
/// Reads the session totals directly from the existing [QuizProvider]
/// (questionsAnswered, correctCount, accuracyPercentage). It does not compute
/// or store any new quiz data — the full analytics dashboard is out of scope.
class ResultScreen extends StatelessWidget {
  final String subject;
  final String topic;

  const ResultScreen({
    super.key,
    required this.subject,
    required this.topic,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.read<QuizProvider>();
    final answered = provider.questionsAnswered;
    final correct = provider.correctCount;
    final accuracy = provider.accuracyPercentage;

    final performance = _performanceMessage(answered, accuracy);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    performance.icon,
                    size: 56,
                    color: performance.color,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Quiz Complete',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 30,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$subject · $topic',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 28),
                  _ScoreCard(
                    correct: correct,
                    answered: answered,
                    accuracy: accuracy,
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: performance.color.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: performance.color.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      performance.message,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 14.5,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        provider.resetSession();
                        context.go(
                          '/quiz?subject=${Uri.encodeComponent(subject)}'
                          '&topic=${Uri.encodeComponent(topic)}',
                        );
                      },
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Retry Quiz'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.buttonFill,
                        foregroundColor: AppColors.buttonText,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        textStyle: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        provider.resetSession();
                        context.go('/welcome');
                      },
                      icon: const Icon(Icons.home_outlined, size: 18),
                      label: const Text('Back to Home'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: BorderSide(
                          color: AppColors.textSecondary.withValues(alpha: 0.3),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        textStyle: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  ({IconData icon, Color color, String message}) _performanceMessage(
    int answered,
    double accuracy,
  ) {
    if (answered == 0) {
      return (
        icon: Icons.info_outline_rounded,
        color: AppColors.textSecondary,
        message:
            'You finished without answering any questions. Give it a try — every attempt sharpens your skills!',
      );
    }
    if (accuracy >= 80) {
      return (
        icon: Icons.emoji_events_rounded,
        color: AppColors.strong,
        message: 'Outstanding work! You have a strong grasp of this topic.',
      );
    }
    if (accuracy >= 60) {
      return (
        icon: Icons.thumb_up_alt_rounded,
        color: AppColors.strong,
        message: 'Good job! A little more practice and you\'ll master this.',
      );
    }
    if (accuracy >= 40) {
      return (
        icon: Icons.trending_up_rounded,
        color: AppColors.moderate,
        message: 'You\'re getting there. Keep practicing to build confidence.',
      );
    }
    return (
      icon: Icons.school_rounded,
      color: AppColors.weak,
      message:
          'This topic needs more review. Revisit the material and try again.',
    );
  }
}

class _ScoreCard extends StatelessWidget {
  final int correct;
  final int answered;
  final double accuracy;

  const _ScoreCard({
    required this.correct,
    required this.answered,
    required this.accuracy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.textSecondary.withValues(alpha: 0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Score',
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$correct / $answered',
            style: GoogleFonts.playfairDisplay(
              fontSize: 44,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _Stat(label: 'Correct', value: '$correct'),
              _Divider(),
              _Stat(label: 'Answered', value: '$answered'),
              _Divider(),
              _Stat(label: 'Accuracy', value: '${accuracy.toStringAsFixed(0)}%'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;

  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 34,
      color: AppColors.textSecondary.withValues(alpha: 0.15),
    );
  }
}
