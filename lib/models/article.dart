class Article {
  final int id;
  final String title;
  final String content;
  final String excerpt;
  final String featuredImage;
  final String author;
  final DateTime publishedDate;
  final String category;
  final String slug;
  final String link;
  final List<String> tags;

  Article({
    required this.id,
    required this.title,
    required this.content,
    required this.excerpt,
    required this.featuredImage,
    required this.author,
    required this.publishedDate,
    required this.category,
    required this.slug,
    required this.link,
    this.tags = const [],
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'] ?? 0,
      title: _parseHtmlString(json['title']?['rendered'] ?? ''),
      content: json['content']?['rendered'] ?? '',
      excerpt: _parseHtmlString(json['excerpt']?['rendered'] ?? ''),
      featuredImage: json['featured_image_url'] ?? '',
      author: json['author_name'] ?? 'Admin',
      publishedDate:
          DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
      category: json['category_name'] ?? 'Uncategorized',
      slug: json['slug'] ?? '',
      link: json['link'] ?? '',
      tags: (json['tags'] as List<dynamic>?)
              ?.map((tag) => tag.toString())
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'excerpt': excerpt,
      'featured_image_url': featuredImage,
      'author_name': author,
      'date': publishedDate.toIso8601String(),
      'category_name': category,
      'slug': slug,
      'link': link,
      'tags': tags,
    };
  }

  static String _parseHtmlString(String htmlString) {
    final RegExp exp = RegExp(r"<[^>]*>", multiLine: true, caseSensitive: true);
    return htmlString.replaceAll(exp, '').trim();
  }

  // Helper method untuk mendapatkan waktu relatif
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(publishedDate);

    if (difference.inDays > 0) {
      return '${difference.inDays} hari yang lalu';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} jam yang lalu';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} menit yang lalu';
    } else {
      return 'Baru saja';
    }
  }

  // Calculate reading time based on content length (average 200 words per minute)
  int get readingTimeMinutes {
    final wordCount = content.split(RegExp(r'\s+')).length;
    return (wordCount / 200).ceil();
  }

  // Get reading time as formatted string
  String get readingTime {
    final minutes = readingTimeMinutes;
    if (minutes < 1) return 'Sebentar';
    if (minutes == 1) return '1 menit baca';
    return '$minutes menit baca';
  }
}
