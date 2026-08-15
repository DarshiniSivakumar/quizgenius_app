import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../models/question_model.dart';
import '../../models/quiz_attempt_model.dart';
import '../../providers/quiz_provider.dart';

/// Interactive quiz experience for QuizGenius AI.
///
/// This screen is a thin UI layer over the existing [QuizProvider] adaptive
/// engine. It does NOT contain any quiz logic of its own — loading questions,
/// submitting answers and computing session stats all live in [QuizProvider]
/// and [QuizService].
///
/// Because the backend engine is forward-only (each submitted answer updates
/// the user's ability score and the next question is chosen adaptively), there
/// is no server concept of "going back". To still offer Previous/Next
/// navigation, this screen keeps a small local, read-only history of answered
/// questions purely for review. It never re-submits or re-scores anything.
class QuizScreen extends StatefulWidget {
  final String subject;
  final String topic;

  /// Optional id of the uploaded material this quiz was generated from.
  /// Received from the route but not required by the adaptive engine.
  final String? materialId;

  const QuizScreen({
    super.key,
    required this.subject,
    required this.topic,
    this.materialId,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

/// A single answered question kept locally for read-only review.
class _AnsweredEntry {
  final QuestionModel question;
  final int selectedIndex;
  final QuizAttemptModel result;

  const _AnsweredEntry({
    required this.question,
    required this.selectedIndex,
    required this.result,
  });
}

class _QuizScreenState extends State<QuizScreen> {
  /// Read-only history of answered questions (for Previous/Next review).
  final List<_AnsweredEntry> _history = [];

  /// Which question is currently on screen.
  /// - `0 .. _history.length - 1` → reviewing an answered question.
  /// - `== _history.length`        → the live, not-yet-answered question.
  int _viewIndex = 0;

  bool _loading = false;
  bool _submitting = false;
  String? _error;

  /// When the current live question started, used to compute time taken.
  DateTime _questionStart = DateTime.now();

  bool get _isLive => _viewIndex >= _history.length;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startQuiz());
  }

  Future<void> _startQuiz() async {
    final provider = context.read<QuizProvider>();
    provider.resetSession();
    _history.clear();
    _viewIndex = 0;
    await _loadQuestion();
  }

  /// Loads a fresh adaptive question and moves the view to it.
  Future<void> _loadQuestion() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final provider = context.read<QuizProvider>();
    try {
      await provider.loadNextQuestion(widget.subject, widget.topic);
      if (!mounted) return;
      setState(() {
        _loading = false;
        _viewIndex = _history.length; // point at the new live question
        _questionStart = DateTime.now();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = _clean(e);
      });
    }
  }

  Future<void> _submit() async {
    final provider = context.read<QuizProvider>();
    final question = provider.currentQuestion;
    final selected = provider.selectedOptionIndex;
    if (question == null || selected == null) return;

    setState(() => _submitting = true);
    try {
      final timeTaken =
          DateTime.now().difference(_questionStart).inMilliseconds / 1000.0;
      final result = await provider.submitCurrentAnswer(timeTaken);
      if (!mounted) return;
      setState(() {
        _history.add(_AnsweredEntry(
          question: question,
          selectedIndex: selected,
          result: result,
        ));
        // Stay on the just-answered question to show feedback.
        _viewIndex = _history.length - 1;
        _submitting = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = _clean(e);
      });
    }
  }

  void _goPrevious() {
    if (_viewIndex > 0) {
      setState(() => _viewIndex--);
    }
  }

  /// Advances forward: through answered history first, then loads a new
  /// adaptive question once the latest answered question is reached.
  Future<void> _goNext() async {
    if (_viewIndex < _history.length - 1) {
      setState(() => _viewIndex++);
    } else {
      await _loadQuestion();
    }
  }

  void _finish() {
    context.go(
      '/quiz-result?subject=${Uri.encodeComponent(widget.subject)}'
      '&topic=${Uri.encodeComponent(widget.topic)}',
    );
  }

  String _clean(Object e) =>
      e.toString().replaceFirst('Exception: ', '').trim();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuizProvider>();

    final QuestionModel? question =
        _isLive ? provider.currentQuestion : _history[_viewIndex].question;
    final int? selectedIndex =
        _isLive ? provider.selectedOptionIndex : _history[_viewIndex].selectedIndex;
    final QuizAttemptModel? result =
        _isLive ? null : _history[_viewIndex].result;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              widget.subject,
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              widget.topic,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: _submitting ? null : _finish,
            child: Text(
              'Finish',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.accent,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: _buildBody(provider, question, selectedIndex, result),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    QuizProvider provider,
    QuestionModel? question,
    int? selectedIndex,
    QuizAttemptModel? result,
  ) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return _MessageState(
        icon: Icons.error_outline,
        iconColor: AppColors.error,
        title: 'Something went wrong',
        message: _error!,
        primaryLabel: 'Try again',
        onPrimary: _loadQuestion,
        secondaryLabel: 'Back to Home',
        onSecondary: () => context.go('/welcome'),
      );
    }

    if (question == null) {
      return _MessageState(
        icon: Icons.inbox_outlined,
        iconColor: AppColors.textSecondary,
        title: 'No questions available',
        message:
            'There are no questions for this topic yet. Please try another topic.',
        primaryLabel: 'Back to Home',
        onPrimary: () => context.go('/welcome'),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ProgressBar(
            questionNumber: _viewIndex + 1,
            answered: provider.questionsAnswered,
            correct: provider.correctCount,
            accuracy: provider.accuracyPercentage,
          ),
          const SizedBox(height: 20),
          _MetaChips(
            subject: question.subject,
            topic: question.topic,
            difficulty: question.difficulty,
          ),
          const SizedBox(height: 20),
          _QuestionCard(text: question.text),
          const SizedBox(height: 16),
          ...List.generate(question.options.length, (i) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _OptionTile(
                index: i,
                label: question.options[i],
                selected: selectedIndex == i,
                // Correct/incorrect states only shown after submission.
                isCorrect: result != null && result.correctOptionIndex == i,
                isWrongSelection: result != null &&
                    selectedIndex == i &&
                    !result.isCorrect,
                locked: !_isLive || _submitting,
                onTap: (!_isLive || _submitting)
                    ? null
                    : () => provider.selectOption(i),
              ),
            );
          }),
          if (result != null) ...[
            const SizedBox(height: 4),
            _FeedbackBanner(
              result: result,
              correctText: question.options[result.correctOptionIndex],
            ),
          ],
          const SizedBox(height: 24),
          _NavBar(
            canGoPrevious: _viewIndex > 0,
            onPrevious: _submitting ? null : _goPrevious,
            primary: _buildPrimaryAction(provider, selectedIndex, result),
          ),
        ],
      ),
    );
  }

  /// Builds the context-dependent primary button:
  /// - Live unanswered question → "Submit Answer".
  /// - Reviewing an earlier answered question → "Next".
  /// - Viewing the latest answered question → "Next Question" (loads new one).
  Widget _buildPrimaryAction(
    QuizProvider provider,
    int? selectedIndex,
    QuizAttemptModel? result,
  ) {
    if (_isLive) {
      final enabled = selectedIndex != null && !_submitting;
      return _PrimaryButton(
        label: 'Submit Answer',
        icon: Icons.check_rounded,
        isLoading: _submitting,
        onPressed: enabled ? _submit : null,
      );
    }

    final isLatest = _viewIndex == _history.length - 1;
    return _PrimaryButton(
      label: isLatest ? 'Next Question' : 'Next',
      icon: Icons.arrow_forward_rounded,
      onPressed: _submitting ? null : _goNext,
    );
  }
}

// --------------------------------------------------------------------------
//  Presentational widgets
// --------------------------------------------------------------------------

class _ProgressBar extends StatelessWidget {
  final int questionNumber;
  final int answered;
  final int correct;
  final double accuracy;

  const _ProgressBar({
    required this.questionNumber,
    required this.answered,
    required this.correct,
    required this.accuracy,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Question $questionNumber',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              '$correct / $answered correct',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: answered == 0 ? 0 : (accuracy / 100).clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: AppColors.textSecondary.withValues(alpha: 0.15),
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          answered == 0
              ? 'Accuracy will appear after your first answer'
              : '${accuracy.toStringAsFixed(0)}% accuracy this session',
          style: GoogleFonts.inter(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _MetaChips extends StatelessWidget {
  final String subject;
  final String topic;
  final double difficulty;

  const _MetaChips({
    required this.subject,
    required this.topic,
    required this.difficulty,
  });

  ({String label, Color color}) get _difficulty {
    if (difficulty < 2) return (label: 'Easy', color: AppColors.strong);
    if (difficulty < 3) return (label: 'Medium', color: AppColors.moderate);
    return (label: 'Hard', color: AppColors.weak);
  }

  @override
  Widget build(BuildContext context) {
    final diff = _difficulty;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _Chip(icon: Icons.subject_rounded, label: subject),
        _Chip(icon: Icons.topic_outlined, label: topic),
        _Chip(
          icon: Icons.bolt_rounded,
          label: diff.label,
          color: diff.color,
          filled: true,
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final bool filled;

  const _Chip({
    required this.icon,
    required this.label,
    this.color,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: filled ? c.withValues(alpha: 0.12) : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: filled
              ? c.withValues(alpha: 0.35)
              : AppColors.textSecondary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: filled ? c : AppColors.textSecondary),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: filled ? c : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  final String text;

  const _QuestionCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
      child: Text(
        text,
        style: GoogleFonts.playfairDisplay(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          height: 1.4,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final int index;
  final String label;
  final bool selected;
  final bool isCorrect;
  final bool isWrongSelection;
  final bool locked;
  final VoidCallback? onTap;

  const _OptionTile({
    required this.index,
    required this.label,
    required this.selected,
    required this.isCorrect,
    required this.isWrongSelection,
    required this.locked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color borderColor = AppColors.textSecondary.withValues(alpha: 0.2);
    Color background = AppColors.cardBackground;
    Color letterBg = AppColors.textSecondary.withValues(alpha: 0.1);
    Color letterColor = AppColors.textPrimary;
    Widget? trailing;

    if (isCorrect) {
      borderColor = AppColors.strong;
      background = AppColors.strong.withValues(alpha: 0.08);
      letterBg = AppColors.strong;
      letterColor = Colors.white;
      trailing = const Icon(Icons.check_circle_rounded,
          color: AppColors.strong, size: 22);
    } else if (isWrongSelection) {
      borderColor = AppColors.weak;
      background = AppColors.weak.withValues(alpha: 0.08);
      letterBg = AppColors.weak;
      letterColor = Colors.white;
      trailing = const Icon(Icons.cancel_rounded,
          color: AppColors.weak, size: 22);
    } else if (selected) {
      borderColor = AppColors.accent;
      background = AppColors.accent.withValues(alpha: 0.06);
      letterBg = AppColors.accent;
      letterColor = Colors.white;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: borderColor,
              width: (selected || isCorrect || isWrongSelection) ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: letterBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  String.fromCharCode(65 + index), // A, B, C, D...
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: letterColor,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    height: 1.35,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedbackBanner extends StatelessWidget {
  final QuizAttemptModel result;
  final String correctText;

  const _FeedbackBanner({
    required this.result,
    required this.correctText,
  });

  @override
  Widget build(BuildContext context) {
    final correct = result.isCorrect;
    final color = correct ? AppColors.strong : AppColors.weak;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                correct
                    ? Icons.check_circle_rounded
                    : Icons.cancel_rounded,
                color: color,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                correct ? 'Correct!' : 'Incorrect',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          if (!correct) ...[
            const SizedBox(height: 8),
            Text(
              'Correct answer: $correctText',
              style: GoogleFonts.inter(
                fontSize: 13.5,
                height: 1.4,
                color: AppColors.textPrimary,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            'Topic mastery: ${_tierLabel(result.updatedTier)}',
            style: GoogleFonts.inter(
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  String _tierLabel(String tier) {
    switch (tier.toLowerCase()) {
      case 'strong':
        return 'Strong';
      case 'moderate':
        return 'Moderate';
      case 'weak':
        return 'Weak';
      default:
        return tier;
    }
  }
}

class _NavBar extends StatelessWidget {
  final bool canGoPrevious;
  final VoidCallback? onPrevious;
  final Widget primary;

  const _NavBar({
    required this.canGoPrevious,
    required this.onPrevious,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        OutlinedButton.icon(
          onPressed: canGoPrevious ? onPrevious : null,
          icon: const Icon(Icons.arrow_back_rounded, size: 18),
          label: const Text('Previous'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textPrimary,
            disabledForegroundColor:
                AppColors.textSecondary.withValues(alpha: 0.4),
            side: BorderSide(
              color: AppColors.textSecondary.withValues(
                alpha: canGoPrevious ? 0.3 : 0.15,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: primary),
      ],
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isLoading;
  final VoidCallback? onPressed;

  const _PrimaryButton({
    required this.label,
    required this.icon,
    this.isLoading = false,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.buttonFill,
          disabledBackgroundColor: AppColors.buttonFill.withValues(alpha: 0.4),
          foregroundColor: AppColors.buttonText,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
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
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.buttonText,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(icon, size: 18),
                ],
              ),
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  const _MessageState({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: iconColor),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.playfairDisplay(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: 220,
              height: 48,
              child: ElevatedButton(
                onPressed: onPrimary,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonFill,
                  foregroundColor: AppColors.buttonText,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  primaryLabel,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.buttonText,
                  ),
                ),
              ),
            ),
            if (secondaryLabel != null && onSecondary != null) ...[
              const SizedBox(height: 12),
              TextButton(
                onPressed: onSecondary,
                child: Text(
                  secondaryLabel!,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
