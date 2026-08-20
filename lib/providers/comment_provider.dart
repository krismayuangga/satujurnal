import 'package:flutter/material.dart';
import '../models/comment.dart';
import '../services/wordpress_service.dart';

class CommentProvider extends ChangeNotifier {
  final WordPressService _service = WordPressService();
  List<Comment> _comments = [];
  bool _loading = false;
  String? _error;

  List<Comment> get comments => _comments;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchComments(int postId) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _comments = await _service.getComments(postId: postId);
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<bool> sendComment({
    required int postId,
    required String authorName,
    required String authorEmail,
    required String content,
    int? parent,
  }) async {
    try {
      final result = await _service.postComment(
        postId: postId,
        authorName: authorName,
        authorEmail: authorEmail,
        content: content,
        parent: parent,
      );
      if (result) {
        await fetchComments(postId);
      }
      return result;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
