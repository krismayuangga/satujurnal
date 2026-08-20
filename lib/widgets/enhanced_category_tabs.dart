import 'package:flutter/material.dart';
import '../models/category.dart' as models;

class EnhancedCategoryTabs extends StatefulWidget {
  final List<models.Category> categories;
  final Function(String?) onCategorySelected;
  final String? selectedCategory;

  const EnhancedCategoryTabs({
    super.key,
    required this.categories,
    required this.onCategorySelected,
    this.selectedCategory,
  });

  @override
  State<EnhancedCategoryTabs> createState() => _EnhancedCategoryTabsState();
}

class _EnhancedCategoryTabsState extends State<EnhancedCategoryTabs> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.categories.isEmpty) {
      return const SizedBox.shrink();
    }

    // Filter categories untuk yang relevan
    final relevantCategories = widget.categories.where((cat) {
      final name = cat.name.toLowerCase();
      return !name.contains('uncategorized') && cat.count > 0;
    }).toList();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(
                  Icons.category_outlined,
                  size: 20,
                  color: Colors.red,
                ),
                const SizedBox(width: 8),
                Text(
                  'Kategori Berita',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 50,
            child: ListView.builder(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: relevantCategories.length + 1, // +1 untuk "Semua"
              itemBuilder: (context, index) {
                if (index == 0) {
                  // Tab "Semua"
                  return _buildCategoryChip(
                    label: 'Semua',
                    count: null,
                    isSelected: widget.selectedCategory == null,
                    onTap: () => widget.onCategorySelected(null),
                    icon: Icons.apps,
                  );
                }

                final category = relevantCategories[index - 1];
                return _buildCategoryChip(
                  label: category.name,
                  count: category.count,
                  isSelected: widget.selectedCategory == category.id.toString(),
                  onTap: () =>
                      widget.onCategorySelected(category.id.toString()),
                  icon: _getCategoryIcon(category.name),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip({
    required String label,
    int? count,
    required bool isSelected,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(25),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: isSelected
                ? const LinearGradient(
                    colors: [Color(0xFFD32F2F), Color(0xFFB71C1C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: isSelected ? null : Colors.grey[100],
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: isSelected ? Colors.transparent : Colors.grey[300]!,
              width: 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.red.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 16,
                  color: isSelected ? Colors.white : Colors.grey[600],
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey[700],
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              if (count != null && count > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white.withValues(alpha: 0.2)
                        : Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    count.toString(),
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.red,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String categoryName) {
    final name = categoryName.toLowerCase();

    if (name.contains('regional') || name.contains('daerah')) {
      return Icons.location_on;
    } else if (name.contains('nasional')) {
      return Icons.flag;
    } else if (name.contains('politik')) {
      return Icons.how_to_vote;
    } else if (name.contains('ekonomi') || name.contains('bisnis')) {
      return Icons.trending_up;
    } else if (name.contains('olahraga') || name.contains('sport')) {
      return Icons.sports_soccer;
    } else if (name.contains('teknologi') || name.contains('tech')) {
      return Icons.computer;
    } else if (name.contains('pendidikan')) {
      return Icons.school;
    } else if (name.contains('kesehatan')) {
      return Icons.health_and_safety;
    } else if (name.contains('hiburan') || name.contains('entertainment')) {
      return Icons.movie;
    } else if (name.contains('opini') || name.contains('editorial')) {
      return Icons.edit;
    } else {
      return Icons.article;
    }
  }
}
