import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

/// Comprehensive GATE content screen showing exam info, statistics, cutoffs, and practice questions.
class GateContentScreen extends StatefulWidget {
  const GateContentScreen({super.key});

  @override
  State<GateContentScreen> createState() => _GateContentScreenState();
}

class _GateContentScreenState extends State<GateContentScreen> {
  // Track which question is expanded
  int? _expandedQuestionIndex;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Text(
                'GATE Preparation',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Access branch-wise topics, mock tests, and study materials',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // Start GATE Prep Button
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    context.push('/subjects?tab=1');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonFill,
                    foregroundColor: AppColors.buttonText,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Start GATE Prep',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 48),

              // About GATE Section
              _buildSectionCard(
                'About GATE',
                'The Graduate Aptitude Test in Engineering (GATE) is an all-India examination that primarily tests comprehensive understanding of undergraduate subjects in engineering and science. GATE scores are used for admissions to Master\'s programs and Doctoral programs in Indian institutes of higher education with financial assistance provided by MHRD and other government agencies.',
              ),
              const SizedBox(height: 24),

              // Last 5 Years Statistics
              _buildStatisticsSection(),
              const SizedBox(height: 24),

              // Category-wise Cutoff Marks
              _buildCutoffSection(),
              const SizedBox(height: 24),

              // Practice Questions
              _buildPracticeQuestionsSection(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  /// Build a section card with title and content
  Widget _buildSectionCard(String title, String content) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.textSecondary.withOpacity(0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  /// Build statistics section for last 5 years
  Widget _buildStatisticsSection() {
    final statistics = [
      {
        'year': '2024',
        'venue': 'Multiple cities across India',
        'participants': '9,21,000',
        'branches': '29 papers',
      },
      {
        'year': '2023',
        'venue': 'Multiple cities across India',
        'participants': '8,91,000',
        'branches': '29 papers',
      },
      {
        'year': '2022',
        'venue': 'Multiple cities across India',
        'participants': '8,54,000',
        'branches': '29 papers',
      },
      {
        'year': '2021',
        'venue': 'Multiple cities across India',
        'participants': '8,12,000',
        'branches': '27 papers',
      },
      {
        'year': '2020',
        'venue': 'Multiple cities across India',
        'participants': '8,58,000',
        'branches': '25 papers',
      },
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.textSecondary.withOpacity(0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'GATE Statistics - Last 5 Years',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          
          // Table header
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 1,
                  child: Text(
                    'Year',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Venue',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Participants',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    'Papers',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Table rows
          ...statistics.map((stat) => Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.textSecondary.withOpacity(0.1),
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 1,
                  child: Text(
                    stat['year']!,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    stat['venue']!,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    stat['participants']!,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    stat['branches']!,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  /// Build cutoff section for different categories
  Widget _buildCutoffSection() {
    final cutoffs = [
      {'category': 'General', 'cutoff': '25.0 (Out of 100)'},
      {'category': 'OBC-NCL', 'cutoff': '22.5 (Out of 100)'},
      {'category': 'SC', 'cutoff': '16.67 (Out of 100)'},
      {'category': 'ST', 'cutoff': '16.67 (Out of 100)'},
      {'category': 'EWS', 'cutoff': '22.5 (Out of 100)'},
      {'category': 'PwD', 'cutoff': '16.67 (Out of 100)'},
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.textSecondary.withOpacity(0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'GATE 2024 - Category-wise Cutoff Marks (CSE)',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Qualifying marks for GATE 2024',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),

          // Cutoff cards
          ...cutoffs.map((cutoff) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.textSecondary.withOpacity(0.1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  cutoff['category']!,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    cutoff['cutoff']!,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent,
                    ),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  /// Build practice questions section
  Widget _buildPracticeQuestionsSection() {
    final questions = [
      {
        'question': 'What is the time complexity of binary search in a sorted array?',
        'answer': 'O(log n). Binary search works by repeatedly dividing the search interval in half. If the value of the search key is less than the item in the middle of the interval, narrow the interval to the lower half. Otherwise, narrow it to the upper half. This halving process continues until the value is found or the interval is empty.',
      },
      {
        'question': 'Explain the difference between a stack and a queue.',
        'answer': 'Stack follows LIFO (Last In First Out) principle where the last element inserted is the first one to be removed. Operations are push and pop. Queue follows FIFO (First In First Out) principle where the first element inserted is the first one to be removed. Operations are enqueue and dequeue. Stack is used in recursion, expression evaluation, backtracking. Queue is used in BFS, CPU scheduling, IO buffers.',
      },
      {
        'question': 'What is a deadlock in operating systems?',
        'answer': 'Deadlock is a situation where a set of processes are blocked because each process is holding a resource and waiting for another resource acquired by some other process. Four necessary conditions for deadlock are: 1) Mutual Exclusion, 2) Hold and Wait, 3) No Preemption, and 4) Circular Wait. Deadlock can be prevented by breaking any of these conditions.',
      },
      {
        'question': 'What is normalization in databases? Explain 1NF, 2NF, and 3NF.',
        'answer': '1NF (First Normal Form): Each table cell should contain a single value, and each record needs to be unique. 2NF (Second Normal Form): Must be in 1NF and all non-key attributes are fully functional dependent on the primary key. 3NF (Third Normal Form): Must be in 2NF and no transitive dependency exists (non-key attributes should not depend on other non-key attributes).',
      },
      {
        'question': 'Explain the OSI model and its layers.',
        'answer': 'OSI (Open Systems Interconnection) has 7 layers: 1) Physical - transmits raw bits, 2) Data Link - frames, error detection, 3) Network - routing, IP addressing, 4) Transport - TCP/UDP, reliable delivery, 5) Session - establishes/manages connections, 6) Presentation - data encryption/compression, 7) Application - end-user services (HTTP, FTP, SMTP).',
      },
      {
        'question': 'What is the difference between TCP and UDP?',
        'answer': 'TCP (Transmission Control Protocol) is connection-oriented, provides reliable data transfer, has error checking, flow control, and retransmission of lost packets. Used for applications where data integrity is critical (web browsing, email). UDP (User Datagram Protocol) is connectionless, faster but unreliable, no error checking or retransmission. Used for real-time applications (video streaming, gaming, DNS).',
      },
      {
        'question': 'Explain Dynamic Programming with an example.',
        'answer': 'Dynamic Programming solves complex problems by breaking them into simpler subproblems and storing their solutions to avoid redundant calculations. Two approaches: 1) Memoization (top-down), 2) Tabulation (bottom-up). Example: Fibonacci sequence - instead of recalculating F(n-1) and F(n-2) repeatedly, store results in an array. Time complexity improves from O(2^n) to O(n).',
      },
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.textSecondary.withOpacity(0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Practice Questions',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Click on any question to reveal the answer',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),

          // Questions list
          ...List.generate(questions.length, (index) {
            final question = questions[index];
            final isExpanded = _expandedQuestionIndex == index;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isExpanded
                      ? AppColors.accent.withOpacity(0.3)
                      : AppColors.textSecondary.withOpacity(0.1),
                ),
              ),
              child: InkWell(
                onTap: () {
                  setState(() {
                    _expandedQuestionIndex = isExpanded ? null : index;
                  });
                },
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Center(
                              child: Text(
                                'Q${index + 1}',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.accent,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              question['question']!,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Icon(
                            isExpanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: AppColors.accent,
                            size: 24,
                          ),
                        ],
                      ),
                      
                      // Answer (shown when expanded)
                      if (isExpanded) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.only(left: 40),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.accent.withOpacity(0.2),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    size: 16,
                                    color: AppColors.strong,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Answer',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.strong,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                question['answer']!,
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                  height: 1.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
