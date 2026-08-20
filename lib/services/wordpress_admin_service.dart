import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class WordPressAdminService {
  /// Upload gambar ke WordPress dan dapatkan URL gambar
  Future<String?> uploadImage(String imagePath) async {
    final url = Uri.parse('$baseUrl/wp/v2/media');
    final request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $_jwtToken';
    request.files.add(await http.MultipartFile.fromPath('file', imagePath));
    final response = await request.send();
    if (response.statusCode == 201) {
      final respStr = await response.stream.bytesToString();
      final data = jsonDecode(respStr);
      return data['source_url'] as String?;
    }
    return null;
  }

  final String baseUrl;
  String? _jwtToken;

  WordPressAdminService({required this.baseUrl});

  String? get jwtToken => _jwtToken;
  set jwtToken(String? token) => _jwtToken = token;

  /// Login admin ke WordPress dan dapatkan JWT token
  Future<bool> loginAdmin({
    required String username,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/jwt-auth/v1/token');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _jwtToken = data['token'];
      return true;
    } else {
      return false;
    }
  }

  /// Validasi token JWT
  Future<bool> validateToken() async {
    if (_jwtToken == null) return false;
    final url = Uri.parse('$baseUrl/jwt-auth/v1/token/validate');
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $_jwtToken',
        'Content-Type': 'application/json',
      },
    );
    return response.statusCode == 200;
  }

  /// Posting berita ke WordPress
  Future<bool> postBerita({
    required String title,
    required String content,
    String status = 'publish',
    List<int>? categories,
    String? featuredImagePath,
    List<String>? tags,
  }) async {
    if (_jwtToken == null) return false;
    int? featuredMediaId;
    // Upload featured image jika ada
    if (featuredImagePath != null) {
      try {
        final mediaUrl = Uri.parse('$baseUrl/wp/v2/media');
        List<int> imageBytes;

        // Handle both local files and URLs
        if (featuredImagePath.startsWith('http')) {
          imageBytes = await http.readBytes(Uri.parse(featuredImagePath));
        } else {
          imageBytes = await File(featuredImagePath).readAsBytes();
        }

        final mediaResponse = await http.post(
          mediaUrl,
          headers: {
            'Authorization': 'Bearer $_jwtToken',
            'Content-Disposition': 'attachment; filename="featured.jpg"',
            'Content-Type': 'image/jpeg',
          },
          body: imageBytes,
        );
        if (mediaResponse.statusCode == 201) {
          final mediaData = jsonDecode(mediaResponse.body);
          featuredMediaId = mediaData['id'];
        }
      } catch (e) {
        print('Error uploading featured image: $e');
      }
    }
    final url = Uri.parse('$baseUrl/wp/v2/posts');
    final body = {
      'title': title,
      'content': content,
      'status': status,
      if (categories != null && categories.isNotEmpty) 'categories': categories,
      if (featuredMediaId != null) 'featured_media': featuredMediaId,
      // TODO: Tags support - WordPress REST API may require tag IDs, not names
      // if (tags != null && tags.isNotEmpty) 'tags': tags,
    };
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $_jwtToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode != 201) {
      print('Post berita error: ${response.statusCode}');
      print('Response: ${response.body}');
    }

    return response.statusCode == 201;
  }
}
