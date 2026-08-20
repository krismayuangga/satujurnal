import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/article.dart';
import '../models/category.dart' as models;
import '../services/wordpress_service.dart';

class NewsProvider with ChangeNotifier {
  // Trending articles dummy: ambil 5 artikel terbaru
  List<Article>? get trendingArticles {
    if (_articles.length >= 5) {
      return _articles.sublist(0, 5);
    } else if (_articles.isNotEmpty) {
      return _articles;
    }
    return null;
  }

  final WordPressService _wordPressService = WordPressService();

  List<Article> _articles = [];
  List<Article> _breakingNews = [];
  List<models.Category> _categories = [];

  bool _isLoading = false;
  bool _hasError = false;
  String _errorMessage = '';

  int _currentPage = 1;
  bool _hasMoreData = true;
  String? _selectedCategory;
  String _searchQuery = '';

  // Getters
  List<Article> get articles => _articles;
  List<Article> get breakingNews => _breakingNews;
  List<models.Category> get categories => _categories;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  String get errorMessage => _errorMessage;
  bool get hasMoreData => _hasMoreData;
  String? get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  // Load initial data
  Future<void> loadInitialData() async {
    _setLoading(true);
    _clearError();

    try {
      // Load breaking news dan articles secara parallel
      await Future.wait([
        loadBreakingNews(),
        loadArticles(refresh: true),
        loadCategories(),
      ]);
    } catch (e) {
      _setError('Gagal memuat data: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Load breaking news
  Future<void> loadBreakingNews() async {
    try {
      _breakingNews = await _wordPressService.getBreakingNews(count: 5);
      // Sort by publishedDate (newest first)
      _breakingNews.sort((a, b) => b.publishedDate.compareTo(a.publishedDate));
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error loading breaking news: $e');
      }
    }
  }

  // Load articles dengan pagination
  Future<void> loadArticles({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _hasMoreData = true;
      _articles.clear();
    }

    if (!_hasMoreData) return;

    try {
      final newArticles = await _wordPressService.getArticles(
        page: _currentPage,
        perPage: 10,
        category: _selectedCategory,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
      );

      if (newArticles.isEmpty) {
        _hasMoreData = false;
      } else {
        if (refresh) {
          _articles = newArticles;
        } else {
          _articles.addAll(newArticles);
        }
        _currentPage++;

        // Sort articles by publishedDate (newest first)
        _articles.sort((a, b) => b.publishedDate.compareTo(a.publishedDate));
      }

      notifyListeners();
    } catch (e) {
      _setError('Gagal memuat artikel: $e');
    }
  }

  // Load categories
  Future<void> loadCategories() async {
    try {
      _categories = await _wordPressService.getCategories();
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error loading categories: $e');
      }
    }
  }

  // Search articles
  Future<void> searchArticles(String query) async {
    _searchQuery = query;
    _setLoading(true);
    _clearError();

    try {
      await loadArticles(refresh: true);
    } catch (e) {
      _setError('Gagal mencari artikel: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Filter by category
  Future<void> filterByCategory(String? categoryId) async {
    _selectedCategory = categoryId;
    _setLoading(true);
    _clearError();

    try {
      await loadArticles(refresh: true);
    } catch (e) {
      _setError('Gagal memfilter artikel: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Get single article
  Future<Article?> getArticle(int id) async {
    try {
      return await _wordPressService.getArticle(id);
    } catch (e) {
      _setError('Gagal memuat artikel: $e');
      return null;
    }
  }

  // Refresh all data
  Future<void> refresh() async {
    await loadInitialData();
  }

  // Clear search
  void clearSearch() {
    _searchQuery = '';
    _selectedCategory = null;
    loadArticles(refresh: true);
  }

  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String message) {
    _hasError = true;
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _hasError = false;
    _errorMessage = '';
    notifyListeners();
  }
}
