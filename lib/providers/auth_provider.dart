import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart' as models;
import 'base_auth_provider.dart';

enum AuthStatus {
  uninitialized,
  authenticated,
  authenticating,
  unauthenticated,
  error,
}

class AuthProvider extends BaseAuthProvider {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: <String>['email']);
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AuthStatus _status = AuthStatus.uninitialized;
  models.AppUser? _user;
  String? _errorMessage;

  AuthStatus get status => _status;
  models.AppUser? get user => _user;
  @override
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isGuest => _status == AuthStatus.unauthenticated;

  // BaseAuthProvider interface implementation
  @override
  models.AppUser? get currentUser => _user;

  @override
  bool get isLoggedIn => _status == AuthStatus.authenticated;

  @override
  bool get isLoading => _status == AuthStatus.authenticating;

  AuthProvider() {
    _firebaseAuth.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    if (firebaseUser == null) {
      _status = AuthStatus.unauthenticated;
      _user = null;
    } else {
      _status = AuthStatus.authenticated;
      await _loadUserData(firebaseUser);
    }
    notifyListeners();
  }

  Future<void> _loadUserData(User firebaseUser) async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .get();

      if (doc.exists) {
        _user = models.AppUser.fromJson({
          'id': firebaseUser.uid,
          ...doc.data()!,
        });
      } else {
        // Buat user baru di Firestore
        _user = models.AppUser(
          id: firebaseUser.uid,
          email: firebaseUser.email!,
          displayName: firebaseUser.displayName,
          photoUrl: firebaseUser.photoURL,
          createdAt: DateTime.now(),
        );

        await _firestore
            .collection('users')
            .doc(firebaseUser.uid)
            .set(_user!.toJson());
      }

      // Update last login
      await _firestore.collection('users').doc(firebaseUser.uid).update({
        'lastLoginAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error loading user data: $e');
    }
  }

  // Register dengan Email & Password
  Future<bool> registerWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      _status = AuthStatus.authenticating;
      _errorMessage = null;
      notifyListeners();

      final UserCredential result = await _firebaseAuth
          .createUserWithEmailAndPassword(email: email, password: password);

      if (result.user != null) {
        // Update display name jika ada
        if (displayName != null && displayName.isNotEmpty) {
          await result.user!.updateDisplayName(displayName);
        }

        return true;
      }
      return false;
    } on FirebaseAuthException catch (e) {
      _status = AuthStatus.error;
      _errorMessage = _getErrorMessage(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = 'Terjadi kesalahan: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  // Login dengan Email & Password
  Future<bool> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      _status = AuthStatus.authenticating;
      _errorMessage = null;
      notifyListeners();

      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return true;
    } on FirebaseAuthException catch (e) {
      _status = AuthStatus.error;
      _errorMessage = _getErrorMessage(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = 'Terjadi kesalahan: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  // Login dengan Google
  @override
  Future<bool> signInWithGoogle() async {
    try {
      _status = AuthStatus.authenticating;
      _errorMessage = null;
      notifyListeners();

      print('Starting Google Sign-in...');

      // Method yang sangat basic - hindari semua casting issue
      GoogleSignInAccount? account;

      try {
        // Clear any existing sign-in
        await _googleSignIn.signOut();
        print('Previous session cleared');

        // Sign in
        account = await _googleSignIn.signIn();
        print('Google Sign-in completed, account: ${account?.email}');
      } catch (signInError) {
        print('Error during Google Sign-in: $signInError');
        throw Exception('Google Sign-in failed: $signInError');
      }

      if (account == null) {
        print('User cancelled Google Sign-in');
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return false;
      }

      // Get tokens dengan cara yang lebih aman
      String? accessToken;
      String? idToken;

      try {
        final auth = await account.authentication;
        accessToken = auth.accessToken;
        idToken = auth.idToken;
        print(
          'Tokens obtained - Access: ${accessToken != null}, ID: ${idToken != null}',
        );
      } catch (tokenError) {
        print('Error getting tokens: $tokenError');
        throw Exception('Token retrieval failed: $tokenError');
      }

      // Firebase authentication
      try {
        final credential = GoogleAuthProvider.credential(
          accessToken: accessToken,
          idToken: idToken,
        );

        print('Firebase credential created, attempting sign-in...');
        final result = await _firebaseAuth.signInWithCredential(credential);

        if (result.user != null) {
          print('Firebase sign-in successful: ${result.user!.email}');
          return true;
        } else {
          throw Exception('Firebase returned null user');
        }
      } catch (firebaseError) {
        print('Firebase authentication error: $firebaseError');
        throw Exception('Firebase auth failed: $firebaseError');
      }
    } catch (error) {
      print('Final Google Sign-in error: $error');
      _status = AuthStatus.error;
      _errorMessage =
          'Login Google gagal: ${error.toString().replaceAll('Exception: ', '')}';
      notifyListeners();
      return false;
    }
  }

  // Reset Password
  @override
  Future<bool> resetPassword(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getErrorMessage(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  // Sign Out
  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    await _googleSignIn.signOut();
    _status = AuthStatus.unauthenticated;
    _user = null;
    notifyListeners();
  }

  // Bookmark Article
  Future<bool> toggleBookmark(String articleId) async {
    if (_user == null) return false;

    try {
      final updatedBookmarks = List<String>.from(_user!.bookmarkedArticles);

      if (updatedBookmarks.contains(articleId)) {
        updatedBookmarks.remove(articleId);
      } else {
        updatedBookmarks.add(articleId);
      }

      await _firestore.collection('users').doc(_user!.id).update({
        'bookmarkedArticles': updatedBookmarks,
      });

      _user = _user!.copyWith(bookmarkedArticles: updatedBookmarks);
      notifyListeners();
      return true;
    } catch (e) {
      print('Error toggling bookmark: $e');
      return false;
    }
  }

  // Update Favorite Categories
  Future<bool> updateFavoriteCategories(List<String> categories) async {
    if (_user == null) return false;

    try {
      await _firestore.collection('users').doc(_user!.id).update({
        'favoriteCategories': categories,
      });

      _user = _user!.copyWith(favoriteCategories: categories);
      notifyListeners();
      return true;
    } catch (e) {
      print('Error updating favorite categories: $e');
      return false;
    }
  }

  String _getErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'weak-password':
        return 'Password terlalu lemah';
      case 'email-already-in-use':
        return 'Email sudah digunakan';
      case 'user-not-found':
        return 'User tidak ditemukan';
      case 'wrong-password':
        return 'Password salah';
      case 'invalid-email':
        return 'Format email tidak valid';
      case 'user-disabled':
        return 'Akun telah dinonaktifkan';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan, coba lagi nanti';
      case 'operation-not-allowed':
        return 'Operasi tidak diizinkan';
      default:
        return 'Terjadi kesalahan yang tidak diketahui';
    }
  }

  @override
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // BaseAuthProvider interface implementations
  @override
  Future<bool> signInWithEmail(String email, String password) async {
    return await signInWithEmailAndPassword(email: email, password: password);
  }

  @override
  Future<bool> registerWithEmail(
    String email,
    String password,
    String name,
  ) async {
    return await registerWithEmailAndPassword(
      email: email,
      password: password,
      displayName: name,
    );
  }

  @override
  Future<void> updateUserProfile({String? name, String? photoUrl}) async {
    if (_user == null) return;

    try {
      final Map<String, dynamic> updates = {};
      if (name != null) updates['displayName'] = name;
      if (photoUrl != null) updates['photoUrl'] = photoUrl;

      if (updates.isNotEmpty) {
        await _firestore.collection('users').doc(_user!.id).update(updates);
        _user = _user!.copyWith(
          displayName: name ?? _user!.displayName,
          photoUrl: photoUrl ?? _user!.photoUrl,
        );
        notifyListeners();
      }
    } catch (e) {
      print('Error updating user profile: $e');
    }
  }

  @override
  Future<void> deleteAccount() async {
    if (_firebaseAuth.currentUser == null) return;

    try {
      // Delete user data from Firestore
      await _firestore
          .collection('users')
          .doc(_firebaseAuth.currentUser!.uid)
          .delete();

      // Delete Firebase Auth account
      await _firebaseAuth.currentUser!.delete();

      _status = AuthStatus.unauthenticated;
      _user = null;
      notifyListeners();
    } catch (e) {
      print('Error deleting account: $e');
      _errorMessage = 'Gagal menghapus akun: $e';
      notifyListeners();
    }
  }

  @override
  Future<void> addBookmark(String articleId) async {
    if (_user == null) return;

    try {
      final List<String> bookmarks = List<String>.from(
        _user!.bookmarkedArticles,
      );
      if (!bookmarks.contains(articleId)) {
        bookmarks.add(articleId);
        await _firestore.collection('users').doc(_user!.id).update({
          'bookmarkedArticles': bookmarks,
        });
        _user = _user!.copyWith(bookmarkedArticles: bookmarks);
        notifyListeners();
      }
    } catch (e) {
      print('Error adding bookmark: $e');
    }
  }

  @override
  Future<void> removeBookmark(String articleId) async {
    if (_user == null) return;

    try {
      final List<String> bookmarks = List<String>.from(
        _user!.bookmarkedArticles,
      );
      if (bookmarks.remove(articleId)) {
        await _firestore.collection('users').doc(_user!.id).update({
          'bookmarkedArticles': bookmarks,
        });
        _user = _user!.copyWith(bookmarkedArticles: bookmarks);
        notifyListeners();
      }
    } catch (e) {
      print('Error removing bookmark: $e');
    }
  }

  @override
  bool isBookmarked(String articleId) {
    return _user?.bookmarkedArticles.contains(articleId) ?? false;
  }

  @override
  List<String> getBookmarks() {
    return _user?.bookmarkedArticles ?? [];
  }

  @override
  Future<void> initialize() async {
    // Already initialized in constructor with authStateChanges listener
    // This method is for compatibility with BaseAuthProvider
  }

  // Update updateNotificationSettings to match BaseAuthProvider signature
  @override
  Future<void> updateNotificationSettings({
    bool? pushNotifications,
    bool? emailNotifications,
    List<String>? favoriteCategories,
  }) async {
    if (_user == null) return;

    try {
      final Map<String, dynamic> updates = {};

      if (pushNotifications != null) {
        updates['notificationsEnabled'] = pushNotifications;
      }

      if (emailNotifications != null) {
        updates['emailNotifications'] = emailNotifications;
      }

      if (favoriteCategories != null) {
        updates['favoriteCategories'] = favoriteCategories;
      }

      if (updates.isNotEmpty) {
        await _firestore.collection('users').doc(_user!.id).update(updates);

        _user = _user!.copyWith(
          notificationsEnabled:
              pushNotifications ?? _user!.notificationsEnabled,
          favoriteCategories: favoriteCategories ?? _user!.favoriteCategories,
        );
        notifyListeners();
      }
    } catch (e) {
      print('Error updating notification settings: $e');
    }
  }
}
