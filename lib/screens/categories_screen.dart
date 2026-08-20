import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart' as models;
import '../providers/news_provider.dart';
import '../widgets/article_card.dart';
import '../widgets/category_tabs.dart';
import '../screens/article_detail_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  int _selectedTabIndex = 0;
  List<String> _tabCategories = ['Semua'];
  Map<String, List<models.Category>> _groupedCategories = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<NewsProvider>().loadCategories();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Kategori Berita',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        backgroundColor: isDarkMode ? Colors.grey[850] : Colors.white,
        foregroundColor: isDarkMode ? Colors.white : Colors.black87,
        elevation: 0,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: isDarkMode ? Colors.grey[700] : Colors.grey[200],
          ),
        ),
      ),
      body: Consumer<NewsProvider>(
        builder: (context, newsProvider, child) {
          if (newsProvider.isLoading) {
            return Center(
              child: CircularProgressIndicator(
                color: const Color(0xFF2196F3), // Ubah ke biru
                strokeWidth: 2,
              ),
            );
          }

          if (newsProvider.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Gagal memuat kategori',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    newsProvider.errorMessage,
                    style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => newsProvider.loadCategories(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2196F3), // Ubah ke biru
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            );
          }

          final categories = newsProvider.categories.where((cat) {
            final name = cat.name.toLowerCase();
            return !name.contains('uncategorized') && cat.count > 0;
          }).toList();

          if (categories.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.category_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada kategori',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }

          // Group categories by type
          _groupedCategories = _groupCategoriesByType(categories);
          _tabCategories = _groupedCategories.keys.toList();

          // Ensure selected index is valid
          if (_selectedTabIndex >= _tabCategories.length) {
            _selectedTabIndex = 0;
          }

          return Column(
            children: [
              // Simple Horizontal Tab Bar (like news websites)
              Container(
                width: double.infinity,
                color: isDarkMode ? Colors.grey[850] : Colors.white,
                padding: const EdgeInsets.all(16),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _tabCategories.asMap().entries.map((entry) {
                      final index = entry.key;
                      final categoryType = entry.value;
                      final isSelected = index == _selectedTabIndex;

                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedTabIndex = index;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF2196F3) // Ubah ke biru
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(25),
                              border: isSelected
                                  ? null
                                  : Border.all(
                                      color: isDarkMode
                                          ? Colors.grey[600]!
                                          : Colors.grey[300]!,
                                      width: 1,
                                    ),
                            ),
                            child: Text(
                              categoryType,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : (isDarkMode
                                          ? Colors.grey[400]
                                          : Colors.grey[700]),
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              // Content for selected tab
              Expanded(
                child: CategoryTabs(
                  categories:
                      _groupedCategories[_tabCategories[_selectedTabIndex]]!,
                  selectedCategory:
                      null, // Tidak ada yang dipilih di menu kategori
                  onCategorySelected: (categoryId) {
                    // Navigate ke halaman artikel kategori
                    if (categoryId != null) {
                      final selectedCategory =
                          _groupedCategories[_tabCategories[_selectedTabIndex]]!
                              .firstWhere(
                                (cat) => cat.id.toString() == categoryId,
                              );
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              CategoryNewsScreen(category: selectedCategory),
                        ),
                      );
                    }
                  },
                  isHomePage: false, // Gunakan grid layout
                  headerTitle:
                      _tabCategories[_selectedTabIndex], // Header dinamis sesuai tab
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Group categories by type (WordPress categories as-is)
  Map<String, List<models.Category>> _groupCategoriesByType(
    List<models.Category> categories,
  ) {
    Map<String, List<models.Category>> grouped = {'Semua': categories};

    // Simple grouping by category characteristics
    List<models.Category> beritaUtama = [];
    List<models.Category> lifestyle = [];
    List<models.Category> bisnis = [];
    List<models.Category> olahraga = [];
    List<models.Category> teknologi = [];
    List<models.Category> lainnya = [];

    for (models.Category category in categories) {
      String name = category.name.toLowerCase();

      if (name.contains('nasional') ||
          name.contains('regional') ||
          name.contains('politik') ||
          name.contains('daerah') ||
          name.contains('breaking') ||
          name.contains('utama')) {
        beritaUtama.add(category);
      } else if (name.contains('gaya hidup') ||
          name.contains('lifestyle') ||
          name.contains('kuliner') ||
          name.contains('travel') ||
          name.contains('fashion') ||
          name.contains('hiburan')) {
        lifestyle.add(category);
      } else if (name.contains('ekonomi') ||
          name.contains('bisnis') ||
          name.contains('keuangan') ||
          name.contains('properti')) {
        bisnis.add(category);
      } else if (name.contains('olahraga') || name.contains('sport')) {
        olahraga.add(category);
      } else if (name.contains('teknologi') ||
          name.contains('digital') ||
          name.contains('gadget')) {
        teknologi.add(category);
      } else {
        lainnya.add(category);
      }
    }

    if (beritaUtama.isNotEmpty) grouped['Berita Utama'] = beritaUtama;
    if (lifestyle.isNotEmpty) grouped['Lifestyle'] = lifestyle;
    if (bisnis.isNotEmpty) grouped['Bisnis'] = bisnis;
    if (olahraga.isNotEmpty) grouped['Olahraga'] = olahraga;
    if (teknologi.isNotEmpty) grouped['Teknologi'] = teknologi;
    if (lainnya.isNotEmpty) grouped['Lainnya'] = lainnya;

    return grouped;
  }

  IconData _getCategoryTypeIcon(String categoryType) {
    switch (categoryType) {
      case 'Semua':
        return Icons.grid_view;
      case 'Berita Utama':
        return Icons.newspaper;
      case 'Lifestyle':
        return Icons.style;
      case 'Bisnis':
        return Icons.business;
      case 'Olahraga':
        return Icons.sports;
      case 'Teknologi':
        return Icons.computer;
      default:
        return Icons.category;
    }
  }

  Widget _buildCategoryGrid(
    BuildContext context,
    List<models.Category> categories,
    bool isDarkMode,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildModernCategoryCard(context, category, isDarkMode),
        );
      },
    );
  }

  Widget _buildModernCategoryCard(
    BuildContext context,
    models.Category category,
    bool isDarkMode,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CategoryNewsScreen(category: category),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 70),
          decoration: BoxDecoration(
            color: isDarkMode ? Colors.grey[800] : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDarkMode ? Colors.grey[700]! : Colors.grey[200]!,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDarkMode ? 0.3 : 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD32F2F).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _getCategoryIcon(category.name),
                    color: const Color(0xFFD32F2F),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        category.name,
                        style: TextStyle(
                          color: isDarkMode ? Colors.white : Colors.black87,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${category.count} berita tersedia',
                        style: TextStyle(
                          color: isDarkMode
                              ? Colors.grey[400]
                              : Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD32F2F).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    category.count.toString(),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFD32F2F),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.arrow_forward_ios,
                  color: isDarkMode ? Colors.grey[500] : Colors.grey[400],
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String categoryName) {
    final name = categoryName.toLowerCase();

    if (name.contains('regional') || name.contains('daerah')) {
      return Icons.location_city;
    } else if (name.contains('nasional')) {
      return Icons.flag_outlined;
    } else if (name.contains('politik')) {
      return Icons.how_to_vote_outlined;
    } else if (name.contains('ekonomi') || name.contains('bisnis')) {
      return Icons.trending_up;
    } else if (name.contains('olahraga') || name.contains('sport')) {
      return Icons.sports_soccer;
    } else if (name.contains('teknologi') || name.contains('tech')) {
      return Icons.developer_mode;
    } else if (name.contains('pendidikan')) {
      return Icons.school_outlined;
    } else if (name.contains('kesehatan')) {
      return Icons.health_and_safety_outlined;
    } else if (name.contains('hiburan') || name.contains('entertainment')) {
      return Icons.movie_outlined;
    } else if (name.contains('opini') || name.contains('editorial')) {
      return Icons.edit_note;
    } else if (name.contains('internasional')) {
      return Icons.public;
    } else if (name.contains('hukum') || name.contains('legal')) {
      return Icons.gavel;
    } else if (name.contains('lingkungan')) {
      return Icons.eco_outlined;
    } else if (name.contains('wisata') || name.contains('travel')) {
      return Icons.flight_takeoff;
    } else if (name.contains('kuliner') || name.contains('food')) {
      return Icons.restaurant;
    } else if (name.contains('otomotif') || name.contains('automotive')) {
      return Icons.directions_car;
    } else if (name.contains('properti') || name.contains('property')) {
      return Icons.home_work;
    } else {
      return Icons.article_outlined;
    }
  }
}

class CategoryNewsScreen extends StatefulWidget {
  final models.Category category;

  const CategoryNewsScreen({super.key, required this.category});

  @override
  State<CategoryNewsScreen> createState() => _CategoryNewsScreenState();
}

class _CategoryNewsScreenState extends State<CategoryNewsScreen> {
  @override
  void initState() {
    super.initState();
    _loadCategoryNews();
  }

  void _loadCategoryNews() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<NewsProvider>().filterByCategory(
          widget.category.id.toString(),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: Text(
          widget.category.name,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        backgroundColor: isDarkMode ? Colors.grey[850] : Colors.white,
        foregroundColor: isDarkMode ? Colors.white : Colors.black87,
        elevation: 0,
        iconTheme: IconThemeData(
          color: isDarkMode ? Colors.white : Colors.black87,
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: isDarkMode ? Colors.grey[700] : Colors.grey[200],
          ),
        ),
      ),
      body: Consumer<NewsProvider>(
        builder: (context, newsProvider, child) {
          if (newsProvider.isLoading && newsProvider.articles.isEmpty) {
            return Center(
              child: CircularProgressIndicator(
                color: const Color(0xFF2196F3),
                strokeWidth: 2,
              ),
            );
          }

          if (newsProvider.hasError && newsProvider.articles.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Gagal memuat berita',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _loadCategoryNews,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2196F3),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            );
          }

          if (newsProvider.articles.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.article_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada berita di kategori ini',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await context.read<NewsProvider>().filterByCategory(
                widget.category.id.toString(),
              );
            },
            color: const Color(0xFF2196F3),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: newsProvider.articles.length,
              itemBuilder: (context, index) {
                final article = newsProvider.articles[index];
                return ArticleCard(
                  article: article,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ArticleDetailScreen(article: article),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
