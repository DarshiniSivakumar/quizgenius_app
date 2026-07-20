import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../models/subject_models.dart';

/// GATE Topic-wise screen showing categorized topics for a specific branch.
///
/// This is the fully-built feature from the dropdown menu.
class GateTopicWiseScreen extends StatelessWidget {
  final String branchId;
  final String branchName;
  final List<Topic> topics;

  const GateTopicWiseScreen({
    super.key,
    required this.branchId,
    required this.branchName,
    required this.topics,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: AppBar(
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
            ),
          ),
          foregroundColor: Colors.white,
          title: Text(
            'GATE $branchId - Topic wise',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 18,
            ),
          ),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Subtitle
                Text(
                  'Practice topic-wise questions for GATE $branchName',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),

                // Categorized topics grid
                _buildCategorizedTopicsGrid(topics),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Builds categorized topics grid (1 or 2 columns based on width)
  Widget _buildCategorizedTopicsGrid(List<Topic> topics) {
    // Group topics by category
    final Map<String, List<Topic>> categorizedTopics = {};
    for (final topic in topics) {
      final category = topic.category ?? 'Other';
      categorizedTopics.putIfAbsent(category, () => []);
      categorizedTopics[category]!.add(topic);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWideScreen = constraints.maxWidth >= 600;
        final columnCount = isWideScreen ? 2 : 1;

        // Split categories into columns
        final categories = categorizedTopics.keys.toList();
        final categoriesPerColumn = (categories.length / columnCount).ceil();

        return isWideScreen
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(columnCount, (columnIndex) {
                  final startIndex = columnIndex * categoriesPerColumn;
                  final endIndex = (startIndex + categoriesPerColumn).clamp(0, categories.length);
                  final columnCategories = categories.sublist(startIndex, endIndex);

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: columnIndex == 0 ? 8 : 0,
                        left: columnIndex == 1 ? 8 : 0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: columnCategories
                            .map((category) => _buildCategorySection(
                                  context,
                                  category,
                                  categorizedTopics[category]!,
                                ))
                            .toList(),
                      ),
                    ),
                  );
                }),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: categories
                    .map((category) => _buildCategorySection(
                          context,
                          category,
                          categorizedTopics[category]!,
                        ))
                    .toList(),
              );
      },
    );
  }

  /// Builds a category section with header and topics
  Widget _buildCategorySection(BuildContext context, String categoryName, List<Topic> topics) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category header
        Container(
          padding: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: AppColors.textSecondary.withOpacity(0.2),
                width: 1,
              ),
            ),
          ),
          child: Text(
            categoryName.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Topics in this category
        ...topics.map((topic) => _buildTopicChip(context, topic)),
        const SizedBox(height: 24),
      ],
    );
  }

  /// Builds a compact topic chip
  Widget _buildTopicChip(BuildContext context, Topic topic) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: () {
            context.push('/quiz?subject=GATE $branchName&topic=${topic.name}');
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                // Tier indicator dot
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: topic.tierColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                // Topic name
                Expanded(
                  child: Text(
                    topic.name,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                // Arrow
                Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: AppColors.textSecondary.withOpacity(0.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
