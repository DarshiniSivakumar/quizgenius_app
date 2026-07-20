import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../common/coming_soon_screen.dart';
import 'gate_content_screen.dart';

/// Exam selector screen - top-level navigation between different exam types.
///
/// Shows 10 exam tabs (GATE, UPSC, JEE, NEET, CAT, SSC CGL, IBPS PO, CLAT, NDA, RRB).
/// GATE is default and shows full existing content.
/// Other 9 exams show "Coming Soon" placeholders.
class ExamSelectorScreen extends StatefulWidget {
  const ExamSelectorScreen({super.key});

  @override
  State<ExamSelectorScreen> createState() => _ExamSelectorScreenState();
}

class _ExamSelectorScreenState extends State<ExamSelectorScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> _exams = [
    'GATE',
    'UPSC',
    'JEE',
    'NEET',
    'CAT',
    'SSC CGL',
    'IBPS PO',
    'CLAT',
    'NDA',
    'RRB',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _exams.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userName = authProvider.currentUser?.name ?? 'User';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(120),
        child: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          flexibleSpace: SafeArea(
            child: Column(
              children: [
                // Top row: branding and menu
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'QuizGenius AI',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      PopupMenuButton<String>(
                        icon: Icon(Icons.menu, color: AppColors.textPrimary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        onSelected: (value) {
                          if (value == 'general') {
                            context.push('/subjects?tab=0');
                          } else if (value == 'upload') {
                            context.push('/upload-material');
                          } else if (value == 'logout') {
                            authProvider.logout();
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'general',
                            child: Row(
                              children: [
                                Icon(Icons.book, size: 20, color: AppColors.textPrimary),
                                const SizedBox(width: 12),
                                Text(
                                  'General Subjects',
                                  style: GoogleFonts.inter(fontSize: 15),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'upload',
                            child: Row(
                              children: [
                                Icon(Icons.upload_file, size: 20, color: AppColors.textPrimary),
                                const SizedBox(width: 12),
                                Text(
                                  'Upload PDF',
                                  style: GoogleFonts.inter(fontSize: 15),
                                ),
                              ],
                            ),
                          ),
                          const PopupMenuDivider(),
                          PopupMenuItem(
                            value: 'logout',
                            child: Row(
                              children: [
                                Icon(Icons.logout, size: 20, color: AppColors.error),
                                const SizedBox(width: 12),
                                Text(
                                  'Log out',
                                  style: GoogleFonts.inter(
                                    fontSize: 15,
                                    color: AppColors.error,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Exam tabs (horizontally scrollable)
                SizedBox(
                  height: 48,
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    indicator: BoxDecoration(
                      color: AppColors.buttonFill,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    labelColor: AppColors.buttonText,
                    unselectedLabelColor: AppColors.textSecondary,
                    labelStyle: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    unselectedLabelStyle: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    dividerColor: Colors.transparent,
                    tabAlignment: TabAlignment.start,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    tabs: _exams.map((exam) {
                      return Tab(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: _exams.indexOf(exam) == _tabController.index
                                  ? Colors.transparent
                                  : AppColors.textSecondary.withOpacity(0.3),
                            ),
                          ),
                          child: Text(exam),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _exams.map((exam) {
          if (exam == 'GATE') {
            // Show existing GATE content (will navigate to subjects screen with GATE tab)
            return _buildGateContent(context);
          } else {
            // Show coming soon for other exams
            return ComingSoonScreen(
              title: '$exam Preparation',
              subtitle: 'Content for $exam is coming soon. Stay tuned!',
            );
          }
        }).toList(),
      ),
    );
  }

  /// GATE content - comprehensive content screen
  Widget _buildGateContent(BuildContext context) {
    return const GateContentScreen();
  }
}
