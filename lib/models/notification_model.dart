class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String category;
  final DateTime timestamp;
  final bool isRead;
  final String? articleId;
  final String? imageUrl;
  final Map<String, dynamic>? data;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.timestamp,
    this.isRead = false,
    this.articleId,
    this.imageUrl,
    this.data,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      category: map['category'] ?? 'general',
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] ?? 0),
      isRead: map['isRead'] ?? false,
      articleId: map['articleId'],
      imageUrl: map['imageUrl'],
      data: map['data'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'category': category,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'isRead': isRead,
      'articleId': articleId,
      'imageUrl': imageUrl,
      'data': data,
    };
  }

  NotificationModel copyWith({
    String? id,
    String? title,
    String? body,
    String? category,
    DateTime? timestamp,
    bool? isRead,
    String? articleId,
    String? imageUrl,
    Map<String, dynamic>? data,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      category: category ?? this.category,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      articleId: articleId ?? this.articleId,
      imageUrl: imageUrl ?? this.imageUrl,
      data: data ?? this.data,
    );
  }

  // Helper untuk kategori icon
  String get categoryIcon {
    switch (category.toLowerCase()) {
      case 'breaking_news':
        return '🚨';
      case 'politik':
        return '🏛️';
      case 'ekonomi':
        return '💰';
      case 'olahraga':
        return '⚽';
      case 'teknologi':
        return '📱';
      case 'hiburan':
        return '🎭';
      case 'kesehatan':
        return '🏥';
      case 'pendidikan':
        return '📚';
      case 'internasional':
        return '🌍';
      default:
        return '📰';
    }
  }

  // Helper untuk format timestamp
  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Baru saja';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} menit lalu';
    } else if (difference.inDays < 1) {
      return '${difference.inHours} jam lalu';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} hari lalu';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }
}
