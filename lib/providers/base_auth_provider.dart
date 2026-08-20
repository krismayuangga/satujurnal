import 'package:flutter/foundation.dart';
import '../models/user.dart';

/// Base abstract class for authentication providers
/// This allows for polymorphic usage of different auth implementations
abstract class BaseAuthProvider extends ChangeNotifier {
  /// Current user
  AppUser? get currentUser;

  /// Authentication state
  bool get isLoggedIn;
  bool get isLoading;
  String? get errorMessage;

  /// Authentication methods
  Future<bool> signInWithEmail(String email, String password);
  Future<bool> registerWithEmail(String email, String password, String name);
  Future<bool> signInWithGoogle();
  Future<bool> resetPassword(String email);
  Future<void> signOut();

  /// User management
  Future<void> updateUserProfile({String? name, String? photoUrl});
  Future<void> deleteAccount();

  /// Bookmark management
  Future<void> addBookmark(String articleId);
  Future<void> removeBookmark(String articleId);
  bool isBookmarked(String articleId);
  List<String> getBookmarks();

  /// Notification preferences
  Future<void> updateNotificationSettings({
    bool? pushNotifications,
    bool? emailNotifications,
    List<String>? favoriteCategories,
  });

  /// Initialize the provider
  Future<void> initialize();

  /// Clear any errors
  void clearError();
}
