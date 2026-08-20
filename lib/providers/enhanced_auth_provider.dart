import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'base_auth_provider.dart';
import '../models/user.dart';

/// Enhanced Auth Provider - Menggunakan Google Sign-In plugin asli
/// Support Email/Password + Native Google Sign-In UI
class EnhancedAuthProvider extends ChangeNotifier implements BaseAuthProvider {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);

  User? _firebaseUser;
  AppUser? _appUser;
  bool _isLoading = false;
  String? _errorMessage;
  List<String> _bookmarks = [];

  @override
  AppUser? get currentUser => _appUser;

  @override
  bool get isLoggedIn => _firebaseUser != null;

  @override
  bool get isLoading => _isLoading;

  @override
  String? get errorMessage => _errorMessage;

  EnhancedAuthProvider() {
    _auth.authStateChanges().listen((user) async {
      print('📍 Auth state changed: ${user?.email ?? 'null'}');
      _firebaseUser = user;
      if (user != null) {
        _appUser = AppUser(
          id: user.uid,
          email: user.email ?? '',
          displayName: user.displayName ?? 'User',
          photoUrl: user.photoURL,
          createdAt: DateTime.now(),
        );
        await _loadUserData();
      } else {
        _appUser = null;
        _bookmarks = [];
      }
      notifyListeners();
    });
  }

  @override
  Future<void> initialize() async {
    print('🚀 EnhancedAuthProvider initialized');
  }

  @override
  Future<bool> signInWithGoogle() async {
    try {
      _setLoading(true);
      clearError();
      print('🔐 Google Sign-in with native Google UI...');

      // Sign out from previous Google session to force account selection
      await _googleSignIn.signOut();

      // Start Google Sign-In flow dengan UI Google asli
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        print('❌ Google Sign-in cancelled by user');
        _setError('Google Sign-in dibatalkan');
        return false;
      }

      print('✅ Google account selected: ${googleUser.email}');

      // Get authentication credentials
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create Firebase credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with Google credentials
      final UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );

      final user = userCredential.user;
      if (user != null) {
        print('✅ Firebase Google Sign-in successful: ${user.email}');
        await _updateUserProfile(user);
        return true;
      } else {
        print('❌ Firebase authentication failed');
        _setError('Firebase authentication gagal');
        return false;
      }
    } catch (e, stackTrace) {
      print('❌ Google Sign-in error: $e');
      print('Stack trace: $stackTrace');

      // Handle specific error types dengan user-friendly messages
      String errorMessage = 'Google Sign-in failed';
      if (e.toString().contains('network_error')) {
        errorMessage =
            'Network error. Please check your connection and try again.';
      } else if (e.toString().contains('sign_in_canceled')) {
        errorMessage = 'Google Sign-in dibatalkan';
      } else if (e.toString().contains('sign_in_failed')) {
        errorMessage = 'Google Sign-in gagal. Silakan coba lagi.';
      } else {
        errorMessage =
            'Google Sign-in error. Silakan coba dengan email/password.';
      }

      _setError(errorMessage);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  @override
  Future<bool> signInWithEmail(String email, String password) async {
    try {
      _setLoading(true);
      clearError();
      print('📧 Email sign-in: $email');

      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        print('✅ Email sign-in successful');
        return true;
      }
      return false;
    } catch (e) {
      print('❌ Email sign-in error: $e');

      // Handle specific error types dengan user-friendly messages
      String errorMessage = 'Sign-in failed';
      if (e.toString().contains('user-not-found')) {
        errorMessage =
            'No account found with this email. Please register first.';
      } else if (e.toString().contains('wrong-password')) {
        errorMessage =
            'Incorrect password. Please try again or reset your password.';
      } else if (e.toString().contains('invalid-email')) {
        errorMessage = 'Invalid email address format.';
      } else if (e.toString().contains('user-disabled')) {
        errorMessage =
            'This account has been disabled. Please contact support.';
      } else if (e.toString().contains('too-many-requests')) {
        errorMessage = 'Too many failed attempts. Please try again later.';
      }

      _setError(errorMessage);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  @override
  Future<bool> registerWithEmail(
    String email,
    String password,
    String name,
  ) async {
    try {
      _setLoading(true);
      clearError();
      print('📝 Registration: $email');

      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user != null) {
        try {
          await user.updateDisplayName(name);
          await _updateUserProfile(user);
        } catch (profileError) {
          print('⚠️ Profile update error (non-critical): $profileError');
          // Don't fail registration for profile update issues
        }
        print('✅ Registration successful');
        return true;
      }
      return false;
    } catch (e) {
      print('❌ Registration error: $e');

      // Handle specific error types
      String errorMessage = 'Registration failed';
      if (e.toString().contains('email-already-in-use')) {
        errorMessage =
            'This email is already registered. Please sign in instead.';
      } else if (e.toString().contains('weak-password')) {
        errorMessage =
            'Password is too weak. Please use a stronger password (min 8 characters).';
      } else if (e.toString().contains('invalid-email')) {
        errorMessage = 'Invalid email address format.';
      }

      _setError(errorMessage);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  @override
  Future<bool> resetPassword(String email) async {
    try {
      _setLoading(true);
      clearError();
      print('🔄 Resetting password for: $email');

      await _auth.sendPasswordResetEmail(email: email);
      print('✅ Password reset email sent');
      return true;
    } catch (e) {
      print('❌ Password reset error: $e');

      String errorMessage = 'Password reset failed';
      if (e.toString().contains('user-not-found')) {
        errorMessage = 'No account found with this email address.';
      } else if (e.toString().contains('invalid-email')) {
        errorMessage = 'Invalid email address format.';
      }

      _setError(errorMessage);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      print('🚪 Signing out user');

      // Sign out dari Google juga
      await _googleSignIn.signOut();
      await _auth.signOut();

      _firebaseUser = null;
      _appUser = null;
      _bookmarks = [];
      notifyListeners();
      print('✅ Sign out successful');
    } catch (e) {
      print('❌ Sign out error: $e');
    }
  }

  /// Force logout and clear all cached data
  Future<void> forceSignOut() async {
    try {
      print('🔴 Force signing out and clearing all data');
      await _googleSignIn.signOut();
      await _auth.signOut();
      _firebaseUser = null;
      _appUser = null;
      _bookmarks = [];
      _errorMessage = null;
      notifyListeners();
      print('✅ Force sign out successful');
    } catch (e) {
      print('❌ Force sign out error: $e');
    }
  }

  @override
  Future<void> updateUserProfile({String? name, String? photoUrl}) async {
    if (_firebaseUser == null) return;

    try {
      print('👤 Updating user profile...');

      if (name != null) {
        await _firebaseUser!.updateDisplayName(name);
      }

      if (photoUrl != null) {
        await _firebaseUser!.updatePhotoURL(photoUrl);
      }

      // Update in Firestore with error handling
      try {
        await _firestore.collection('users').doc(_firebaseUser!.uid).update({
          if (name != null) 'displayName': name,
          if (photoUrl != null) 'photoURL': photoUrl,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } catch (firestoreError) {
        print('⚠️ Firestore update error (non-critical): $firestoreError');
      }

      print('✅ User profile updated');

      // Update local app user
      if (_appUser != null) {
        _appUser = AppUser(
          id: _appUser!.id,
          email: _appUser!.email,
          displayName: name ?? _appUser!.displayName,
          photoUrl: photoUrl ?? _appUser!.photoUrl,
          createdAt: _appUser!.createdAt,
        );
      }

      notifyListeners();
    } catch (e) {
      print('❌ Error updating user profile: $e');
    }
  }

  @override
  Future<void> deleteAccount() async {
    if (_firebaseUser == null) return;

    try {
      print('🗑️ Deleting user account...');

      // Delete user data from Firestore
      try {
        await _firestore.collection('users').doc(_firebaseUser!.uid).delete();
      } catch (firestoreError) {
        print('⚠️ Firestore deletion error (non-critical): $firestoreError');
      }

      // Delete Firebase Auth account
      await _firebaseUser!.delete();

      print('✅ Account deleted successfully');
    } catch (e) {
      print('❌ Error deleting account: $e');
      _setError('Account deletion failed: $e');
    }
  }

  @override
  Future<void> addBookmark(String articleId) async {
    if (_firebaseUser == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(_firebaseUser!.uid)
          .collection('bookmarks')
          .doc(articleId)
          .set({'timestamp': FieldValue.serverTimestamp()});

      _bookmarks.add(articleId);
      notifyListeners();
      print('📌 Bookmark added: $articleId');
    } catch (e) {
      print('❌ Error adding bookmark: $e');
    }
  }

  @override
  Future<void> removeBookmark(String articleId) async {
    if (_firebaseUser == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(_firebaseUser!.uid)
          .collection('bookmarks')
          .doc(articleId)
          .delete();

      _bookmarks.remove(articleId);
      notifyListeners();
      print('📌 Bookmark removed: $articleId');
    } catch (e) {
      print('❌ Error removing bookmark: $e');
    }
  }

  @override
  bool isBookmarked(String articleId) {
    return _bookmarks.contains(articleId);
  }

  @override
  List<String> getBookmarks() {
    return List.unmodifiable(_bookmarks);
  }

  @override
  Future<void> updateNotificationSettings({
    bool? pushNotifications,
    bool? emailNotifications,
    List<String>? favoriteCategories,
  }) async {
    if (_firebaseUser == null) return;

    try {
      print('🔔 Updating notification settings...');

      await _firestore.collection('users').doc(_firebaseUser!.uid).update({
        if (pushNotifications != null) 'pushNotifications': pushNotifications,
        if (emailNotifications != null)
          'emailNotifications': emailNotifications,
        if (favoriteCategories != null)
          'favoriteCategories': favoriteCategories,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Notification settings updated');
    } catch (e) {
      print('❌ Error updating notification settings: $e');
    }
  }

  @override
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Private methods
  Future<void> _loadUserData() async {
    if (_firebaseUser == null) return;

    try {
      print('📊 Loading user data...');
      final bookmarksSnapshot = await _firestore
          .collection('users')
          .doc(_firebaseUser!.uid)
          .collection('bookmarks')
          .get();

      _bookmarks = bookmarksSnapshot.docs.map((doc) => doc.id).toList();
      print('📊 User data loaded: ${_bookmarks.length} bookmarks');
    } catch (e) {
      print('❌ Error loading user data: $e');
      _bookmarks = [];
    }
  }

  Future<void> _updateUserProfile(User user) async {
    try {
      print('👤 Updating user profile in Firestore');
      await _firestore.collection('users').doc(user.uid).set({
        'email': user.email,
        'displayName': user.displayName,
        'photoURL': user.photoURL,
        'lastSignIn': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      print('✅ User profile updated in Firestore');
    } catch (e) {
      print('❌ Error updating user profile: $e');
      // Don't throw error, profile update is not critical for sign-in success
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }
}
