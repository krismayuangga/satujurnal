class Comment {
  final int id;
  final int postId;
  final String authorName;
  final String content;
  final String date;
  final int? parent;

  Comment({
    required this.id,
    required this.postId,
    required this.authorName,
    required this.content,
    required this.date,
    this.parent,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    String rawContent = json['content']['rendered'] ?? '';
    final exp = RegExp(r"<[^>]*>", multiLine: true, caseSensitive: false);
    String plainContent = rawContent.replaceAll(exp, '').trim();
    return Comment(
      id: json['id'],
      postId: json['post'],
      authorName: json['author_name'] ?? '',
      content: plainContent,
      date: json['date'] ?? '',
      parent: json['parent'],
    );
  }
}
