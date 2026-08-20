import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/base_auth_provider.dart';
import '../providers/news_provider.dart';
import '../models/article.dart';
import '../widgets/article_card.dart';
import 'article_detail_screen.dart';
import 'auth/login_screen.dart';

class BookmarkScreen extends StatefulWidget {
  const BookmarkScreen({super.key});

  @override
  State<BookmarkScreen> createState() => _BookmarkScreenState();
}

class _BookmarkScreenState extends State<BookmarkScreen> {
  List<Article> _bookmarkedArticles = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookmarkedArticles();
  }

  Future<void> _loadBookmarkedArticles() async {
    final authProvider = Provider.of<BaseAuthProvider>(context, listen: false);
    final newsProvider = Provider.of<NewsProvider>(context, listen: false);

    if (!authProvider.isLoggedIn) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      setState(() {
        _isLoading = true;
      });

      final bookmarkIds = authProvider.getBookmarks();
      final allArticles = newsProvider.articles;

      // Filter articles yang di-bookmark
      final bookmarkedArticles = allArticles
          .where((article) => bookmarkIds.contains(article.id.toString()))
          .toList();

      setState(() {
        _bookmarkedArticles = bookmarkedArticles;
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Error loading bookmarked articles: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Artikel Tersimpan',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          Consumer<BaseAuthProvider>(
            builder: (context, authProvider, child) {
              if (authProvider.isLoggedIn) {
                return IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _loadBookmarkedArticles,
                  tooltip: 'Refresh Bookmarks',
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<BaseAuthProvider>(
        builder: (context, authProvider, child) {
          // User tidak login
          if (!authProvider.isLoggedIn) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.bookmark_border,
                      size: 80,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Login Diperlukan',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Silakan login untuk menyimpan dan melihat artikel favorit Anda',
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.login),
                      label: const Text('Login'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // Loading state
          if (_isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.red),
            );
          }

          // Empty state
          if (_bookmarkedArticles.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.bookmark_border,
                      size: 80,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Belum Ada Bookmark',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Bookmark artikel menarik dengan menekan ikon bookmark di halaman artikel',
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.explore),
                      label: const Text('Jelajahi Artikel'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // Bookmark list
          return RefreshIndicator(
            onRefresh: _loadBookmarkedArticles,
            color: Colors.red,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _bookmarkedArticles.length,
              itemBuilder: (context, index) {
                final article = _bookmarkedArticles[index];
                return ArticleCard(
                  article: article,
                  showBookmark: true,
                  onTap: () {
                    Navigator.of(context).push(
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
