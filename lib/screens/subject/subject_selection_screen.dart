import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/subject_models.dart';

/// Subject selection screen with tabs for General Subjects and GATE Preparation.
///
/// Tab 0: General Subjects (existing content from earlier builds)
/// Tab 1: GATE Preparation with branch dropdown (CSE default)
///
/// This screen is accessed from the exam selector menu.
class SubjectSelectionScreen extends StatefulWidget {
  const SubjectSelectionScreen({super.key});

  @override
  State<SubjectSelectionScreen> createState() => _SubjectSelectionScreenState();
}

class _SubjectSelectionScreenState extends State<SubjectSelectionScreen>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;
  int _initialTabIndex = 0;

  // GATE branch selection state
  String _selectedBranchId = 'CSE';
  String _selectedBranchName = 'Computer Science and Engineering';

  final List<String> _tabLabels = ['General Subjects', 'GATE Preparation'];

  final Map<String, String> _gateBranches = {
    'CSE': 'Computer Science and Engineering',
    'DA': 'Data Science and Artificial Intelligence',
    'ME': 'Mechanical Engineering',
    'CE': 'Civil Engineering',
    'EC': 'Electronics and Communication',
    'EE': 'Electrical Engineering',
  };

  @override
  void initState() {
    super.initState();
    // Check if tab parameter is provided in query params
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uri = GoRouterState.of(context).uri;
      final tabParam = uri.queryParameters['tab'];
      if (tabParam != null) {
        final tabIndex = int.tryParse(tabParam) ?? 0;
        _initialTabIndex = tabIndex.clamp(0, _tabLabels.length - 1);
      }
      _tabController = TabController(
        length: _tabLabels.length,
        vsync: this,
        initialIndex: _initialTabIndex,
      );
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_tabController == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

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
                // Top row: back button and title
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
                        onPressed: () => context.pop(),
                      ),
                      Text(
                        'Select Subject',
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),

                // Tabs
                if (_tabController != null)
                  TabBar(
                    controller: _tabController!,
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
                    tabs: _tabLabels.map((label) {
                      final index = _tabLabels.indexOf(label);
                      final isSelected = index == _tabController!.index;
                      return Tab(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.transparent
                                  : AppColors.textSecondary.withOpacity(0.3),
                            ),
                          ),
                          child: Text(label),
                        ),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
        ),
      ),
      body: _tabController == null
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController!,
              children: [
                _buildGeneralSubjectsTab(),
                _buildGatePreparationTab(),
              ],
            ),
    );
  }

  /// Tab 0: General Subjects (placeholder for now)
  Widget _buildGeneralSubjectsTab() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.book, size: 64, color: AppColors.textSecondary.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(
              'General Subjects',
              style: GoogleFonts.playfairDisplay(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Coming soon',
              style: GoogleFonts.inter(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Tab 1: GATE Preparation with branch dropdown
  Widget _buildGatePreparationTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Branch dropdown
              Row(
                children: [
                  Text(
                    'Select Branch:',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.textSecondary.withOpacity(0.3),
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedBranchId,
                          isExpanded: true,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _selectedBranchId = value;
                                _selectedBranchName = _gateBranches[value]!;
                              });
                            }
                          },
                          items: _gateBranches.entries.map((entry) {
                            return DropdownMenuItem(
                              value: entry.key,
                              child: Text('${entry.key} - ${entry.value}'),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Topics list for selected branch
              _buildTopicsGrid(_getTopicsForBranch(_selectedBranchId)),
            ],
          ),
        ),
      ),
    );
  }

  /// Get mock topics for a branch (CSE has real data, others are stubs)
  List<Topic> _getTopicsForBranch(String branchId) {
    if (branchId == 'CSE') {
      return [
        Topic(
          name: 'Data Structures',
          category: 'Core Subjects',
          subtopics: [
            'Arrays',
            'Linked Lists',
            'Stacks',
            'Queues',
            'Trees',
            'Binary Search Trees',
            'AVL Trees',
            'B-Trees',
            'Graphs',
            'Hashing',
            'Heaps',
          ],
        ),
        Topic(
          name: 'Algorithms',
          category: 'Core Subjects',
          subtopics: [
            'Sorting Algorithms',
            'Searching Algorithms',
            'Divide and Conquer',
            'Greedy Algorithms',
            'Dynamic Programming',
            'Backtracking',
            'Graph Algorithms',
            'String Matching',
            'Complexity Analysis',
          ],
        ),
        Topic(
          name: 'Operating Systems',
          category: 'Core Subjects',
          subtopics: [
            'Process Management',
            'CPU Scheduling',
            'Process Synchronization',
            'Deadlock',
            'Memory Management',
            'File Systems',
            'Disk Scheduling',
            'System Call',
            'Thread',
          ],
        ),
        Topic(
          name: 'Computer Networks',
          category: 'Core Subjects',
          subtopics: [
            'OSI Model',
            'TCP/IP Protocol',
            'Network Layer',
            'Transport Layer',
            'Application Layer',
            'Data Link Layer',
            'Routing Algorithms',
            'Error Detection',
            'Flow Control',
          ],
        ),
        Topic(
          name: 'Database Management',
          category: 'Core Subjects',
          subtopics: [
            'ER Model',
            'Relational Model',
            'SQL Queries',
            'Normalization',
            'Transactions',
            'Concurrency Control',
            'Indexing',
            'Query Optimization',
          ],
        ),
        Topic(
          name: 'Theory of Computation',
          category: 'Core Subjects',
          subtopics: [
            'Regular Expression',
            'Regular Grammar',
            'Regular Language',
            'Finite Automata',
            'Context Free Grammar',
            'Context Free Language',
            'Push-down Automata',
            'Recursive Language',
            'Turing Machine',
            'Undecidability',
          ],
        ),
        Topic(
          name: 'Compiler Design',
          category: 'Core Subjects',
          subtopics: [
            'Lexical Analysis',
            'Parsing',
            'Syntax-directed Translation',
            'Intermediate Code Generation',
            'Runtime Environment',
            'Matching',
          ],
        ),
        Topic(
          name: 'Digital Logic',
          category: 'Engineering Mathematics',
          subtopics: [
            'Boolean Algebra',
            'Logic Gates',
            'Combinational Circuits',
            'Sequential Circuits',
            'Number Systems',
          ],
        ),
        Topic(
          name: 'Linear Algebra',
          category: 'Engineering Mathematics',
          subtopics: [
            'Matrices',
            'Determinants',
            'Eigenvalues',
            'Vector Spaces',
          ],
        ),
        Topic(
          name: 'Probability',
          category: 'Engineering Mathematics',
          subtopics: [
            'Random Variables',
            'Probability Distributions',
            'Expected Value',
            'Conditional Probability',
          ],
        ),
        Topic(
          name: 'Discrete Mathematics',
          category: 'Engineering Mathematics',
          subtopics: [
            'Set Theory',
            'Relations',
            'Functions',
            'Graph Theory',
            'Combinatorics',
            'Propositional Logic',
          ],
        ),
        Topic(
          name: 'Programming in C',
          category: 'Programming',
          subtopics: [
            'Arithmetic Operation',
            'Conditional Statement',
            'Loops',
            'Array and Pointer',
            'Function',
          ],
        ),
        Topic(
          name: 'Data Structures in C',
          category: 'Programming',
          subtopics: [
            'Arrays Implementation',
            'Linked List Implementation',
            'Stack Implementation',
            'Queue Implementation',
            'Tree Implementation',
          ],
        ),
      ];
    } else if (branchId == 'DA') {
      return [
        Topic(name: 'Machine Learning', category: 'Core Subjects'),
        Topic(name: 'Deep Learning', category: 'Core Subjects'),
        Topic(name: 'Data Mining', category: 'Core Subjects'),
        Topic(name: 'Statistics', category: 'Mathematics'),
      ];
    } else if (branchId == 'ME') {
      return [
        Topic(name: 'Thermodynamics', category: 'Core Subjects'),
        Topic(name: 'Fluid Mechanics', category: 'Core Subjects'),
        Topic(name: 'Heat Transfer', category: 'Core Subjects'),
      ];
    } else if (branchId == 'CE') {
      return [
        Topic(name: 'Structural Analysis', category: 'Core Subjects'),
        Topic(name: 'Concrete Technology', category: 'Core Subjects'),
        Topic(name: 'Surveying', category: 'Core Subjects'),
      ];
    } else if (branchId == 'EC') {
      return [
        Topic(name: 'Analog Electronics', category: 'Core Subjects'),
        Topic(name: 'Digital Electronics', category: 'Core Subjects'),
        Topic(name: 'Communication Systems', category: 'Core Subjects'),
      ];
    } else if (branchId == 'EE') {
      return [
        Topic(name: 'Power Systems', category: 'Core Subjects'),
        Topic(name: 'Control Systems', category: 'Core Subjects'),
        Topic(name: 'Electrical Machines', category: 'Core Subjects'),
      ];
    }
    return [];
  }

  /// Build grid of categorized topics
  Widget _buildTopicsGrid(List<Topic> topics) {
    // Group topics by category
    final Map<String, List<Topic>> categorizedTopics = {};
    for (final topic in topics) {
      final category = topic.category ?? 'Other';
      categorizedTopics.putIfAbsent(category, () => []);
      categorizedTopics[category]!.add(topic);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: categorizedTopics.entries.map((entry) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category header
            Text(
              entry.key,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            // Topics in this category
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.5,
              ),
              itemCount: entry.value.length,
              itemBuilder: (context, index) {
                final topic = entry.value[index];
                return _buildTopicCard(topic);
              },
            ),
            const SizedBox(height: 24),
          ],
        );
      }).toList(),
    );
  }

  /// Build individual topic card
  Widget _buildTopicCard(Topic topic) {
    return InkWell(
      onTap: () {
        // If topic has subtopics, navigate to topic detail screen
        if (topic.subtopics != null && topic.subtopics!.isNotEmpty) {
          final subtopicsParam = topic.subtopics!.join('|');
          context.push(
            '/topic-detail?topic=${Uri.encodeComponent(topic.name)}&category=${Uri.encodeComponent(topic.category ?? 'Topic')}&subject=${Uri.encodeComponent(_selectedBranchName)}&subtopics=${Uri.encodeComponent(subtopicsParam)}',
          );
        } else {
          // If no subtopics, navigate directly to quiz screen
          context.push(
            '/quiz?subject=${Uri.encodeComponent(_selectedBranchName)}&topic=${Uri.encodeComponent(topic.name)}',
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppColors.textSecondary.withOpacity(0.2),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                topic.name,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Show arrow icon if topic has subtopics
            if (topic.subtopics != null && topic.subtopics!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Icon(
                  Icons.arrow_forward_ios,
                  size: 12,
                  color: AppColors.accent,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
