class AppUser {
  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final List<String> bookmarkedArticles;
  final List<String> favoriteCategories;
  final bool notificationsEnabled;
  final DateTime? lastLoginAt;
  final DateTime createdAt;

  AppUser({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.bookmarkedArticles = const [],
    this.favoriteCategories = const [],
    this.notificationsEnabled = true,
    this.lastLoginAt,
    required this.createdAt,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      email: json['email'] as String,
      displayName: json['displayName'] as String?,
      photoUrl: json['photoUrl'] as String?,
      bookmarkedArticles: List<String>.from(json['bookmarkedArticles'] ?? []),
      favoriteCategories: List<String>.from(json['favoriteCategories'] ?? []),
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      lastLoginAt: json['lastLoginAt'] != null
          ? DateTime.parse(json['lastLoginAt'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'bookmarkedArticles': bookmarkedArticles,
      'favoriteCategories': favoriteCategories,
      'notificationsEnabled': notificationsEnabled,
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  AppUser copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    List<String>? bookmarkedArticles,
    List<String>? favoriteCategories,
    bool? notificationsEnabled,
    DateTime? lastLoginAt,
    DateTime? createdAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      bookmarkedArticles: bookmarkedArticles ?? this.bookmarkedArticles,
      favoriteCategories: favoriteCategories ?? this.favoriteCategories,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool get hasBookmarkedArticle => bookmarkedArticles.isNotEmpty;

  bool isArticleBookmarked(String articleId) {
    return bookmarkedArticles.contains(articleId);
  }
}
