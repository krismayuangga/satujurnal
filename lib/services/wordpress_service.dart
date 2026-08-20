import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article.dart';
import '../models/category.dart';
import '../models/comment.dart';

class WordPressService {
  // Post a new comment
  Future<bool> postComment({
    required int postId,
    required String authorName,
    required String authorEmail,
    required String content,
    int? parent,
  }) async {
    const url = 'https://satujurnal.com/wp-json/satujurnal/v1/comment';
    final body = {
      'secret': 'SATUJURNAL_SECRET_KEY',
      'post_id': postId,
      'author_name': authorName,
      'author_email': authorEmail,
      'content': content,
      if (parent != null) 'parent': parent,
    };
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode(body),
      );
      if (response.statusCode == 200) {
        return true;
      } else {
        throw Exception('Gagal mengirim komentar: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error posting comment: $e');
    }
  }

  static const String baseUrl = 'https://satujurnal.com/wp-json/wp/v2';

  // Get articles dengan pagination dan error handling yang lebih baik
  Future<List<Article>> getArticles({
    int page = 1,
    int perPage = 10,
    String? category,
    String? search,
  }) async {
    try {
      String url = '$baseUrl/posts?page=$page&per_page=$perPage&_embed';

      if (category != null && category.isNotEmpty) {
        url += '&categories=$category';
      }

      if (search != null && search.isNotEmpty) {
        url += '&search=${Uri.encodeComponent(search)}';
      }

      final response = await http
          .get(
            Uri.parse(url),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => _parseArticleFromWordPress(json)).toList();
      } else if (response.statusCode == 404) {
        // No more articles
        return [];
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on TimeoutException {
      throw Exception('Koneksi timeout. Periksa internet Anda.');
    } on FormatException {
      throw Exception('Format data tidak valid dari server.');
    } catch (e) {
      throw Exception('Gagal memuat artikel: $e');
    }
  }

  // Get single article by ID
  Future<Article> getArticle(int id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/posts/$id?_embed'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return _parseArticleFromWordPress(data);
      } else {
        throw Exception('Failed to load article: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching article: $e');
    }
  }

  // Get categories
  Future<List<Category>> getCategories() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/categories?per_page=100'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Category.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load categories: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching categories: $e');
    }
  }

  // Get latest breaking news
  Future<List<Article>> getBreakingNews({int count = 5}) async {
    try {
      // Asumsi kategori breaking news memiliki ID tertentu atau tag khusus
      final response = await http.get(
        Uri.parse('$baseUrl/posts?per_page=$count&tags=breaking-news&_embed'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => _parseArticleFromWordPress(json)).toList();
      } else {
        // Fallback ke artikel terbaru jika tidak ada breaking news
        return getArticles(page: 1, perPage: count);
      }
    } catch (e) {
      // Fallback ke artikel terbaru
      return getArticles(page: 1, perPage: count);
    }
  }

  // Helper method untuk parsing artikel dari WordPress API
  Article _parseArticleFromWordPress(Map<String, dynamic> json) {
    String featuredImageUrl = '';
    String authorName = 'Admin';
    String categoryName = 'Uncategorized';

    // Extract featured image
    if (json['_embedded'] != null) {
      final embedded = json['_embedded'];

      // Get featured image
      if (embedded['wp:featuredmedia'] != null &&
          embedded['wp:featuredmedia'].isNotEmpty) {
        featuredImageUrl = embedded['wp:featuredmedia'][0]['source_url'] ?? '';
      }

      // Get author name
      if (embedded['author'] != null && embedded['author'].isNotEmpty) {
        authorName = embedded['author'][0]['name'] ?? 'Admin';
      }

      // Get category name
      if (embedded['wp:term'] != null && embedded['wp:term'].isNotEmpty) {
        for (var termGroup in embedded['wp:term']) {
          if (termGroup.isNotEmpty && termGroup[0]['taxonomy'] == 'category') {
            categoryName = termGroup[0]['name'] ?? 'Uncategorized';
            break;
          }
        }
      }
    }

    return Article(
      id: json['id'] ?? 0,
      title: _parseHtmlString(json['title']?['rendered'] ?? ''),
      content: json['content']?['rendered'] ?? '',
      excerpt: _parseHtmlString(json['excerpt']?['rendered'] ?? ''),
      featuredImage: featuredImageUrl,
      author: authorName,
      publishedDate: DateTime.parse(
        json['date'] ?? DateTime.now().toIso8601String(),
      ),
      category: categoryName,
      slug: json['slug'] ?? '',
      link: json['link'] ?? '',
      tags: [], // Could be enhanced to parse tags
    );
  }

  String _parseHtmlString(String htmlString) {
    final RegExp exp = RegExp(r"<[^>]*>", multiLine: true, caseSensitive: true);
    return htmlString.replaceAll(exp, '').trim();
  }

  // Fetch comments for an article
  Future<List<Comment>> getComments({
    required int postId,
    int page = 1,
    int perPage = 20,
  }) async {
    final url = '$baseUrl/comments?post=$postId&page=$page&per_page=$perPage';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Comment.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load comments: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching comments: $e');
    }
  }
}
