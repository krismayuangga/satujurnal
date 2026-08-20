import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';

/// Provider untuk mengelola state notification settings
class NotificationProvider extends ChangeNotifier {
  final NotificationService _notificationService = NotificationService();

  // Notification settings
  bool _isNotificationsEnabled = true;
  bool _breakingNewsEnabled = true;
  bool _generalNewsEnabled = true;
  final Map<String, bool> _categoryNotifications = {};

  // Categories yang tersedia
  final List<String> _availableCategories = [
    'politik',
    'ekonomi',
    'olahraga',
    'teknologi',
    'hiburan',
    'kesehatan',
    'pendidikan',
    'internasional',
  ];

  // Getters
  bool get isNotificationsEnabled => _isNotificationsEnabled;
  bool get breakingNewsEnabled => _breakingNewsEnabled;
  bool get generalNewsEnabled => _generalNewsEnabled;
  Map<String, bool> get categoryNotifications =>
      Map.from(_categoryNotifications);
  List<String> get availableCategories => List.from(_availableCategories);
  String? get fcmToken => _notificationService.fcmToken;

  /// Initialize notification provider
  Future<void> initialize() async {
    print('🔔 Initializing NotificationProvider...');

    try {
      // Initialize notification service
      await _notificationService.initialize();

      // Load saved settings
      await _loadSettings();

      // Setup initial subscriptions
      await _setupInitialSubscriptions();

      print('✅ NotificationProvider initialized');
    } catch (e) {
      print('❌ Error initializing NotificationProvider: $e');
    }
  }

  /// Load notification settings from SharedPreferences
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      _isNotificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _breakingNewsEnabled = prefs.getBool('breaking_news_enabled') ?? true;
      _generalNewsEnabled = prefs.getBool('general_news_enabled') ?? true;

      // Load category preferences
      for (String category in _availableCategories) {
        _categoryNotifications[category] =
            prefs.getBool('category_${category}_enabled') ?? true;
      }

      print('📱 Notification settings loaded');
      notifyListeners();
    } catch (e) {
      print('❌ Error loading notification settings: $e');
    }
  }

  /// Setup initial topic subscriptions
  Future<void> _setupInitialSubscriptions() async {
    try {
      if (!_isNotificationsEnabled) return;

      // Subscribe to breaking news if enabled
      if (_breakingNewsEnabled) {
        await _notificationService.subscribeToTopic('breaking_news');
      }

      // Subscribe to general news if enabled
      if (_generalNewsEnabled) {
        await _notificationService.subscribeToTopic('general_news');
      }

      // Subscribe to enabled categories
      for (String category in _availableCategories) {
        if (_categoryNotifications[category] == true) {
          await _notificationService.subscribeToTopic('category_$category');
        }
      }

      print('📢 Initial topic subscriptions completed');
    } catch (e) {
      print('❌ Error setting up initial subscriptions: $e');
    }
  }

  /// Toggle general notifications
  Future<void> toggleNotifications(bool enabled) async {
    try {
      _isNotificationsEnabled = enabled;

      if (enabled) {
        // Re-subscribe to enabled topics
        await _setupInitialSubscriptions();
      } else {
        // Unsubscribe from all topics
        await _unsubscribeFromAllTopics();
      }

      // Save setting
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('notifications_enabled', enabled);

      notifyListeners();
      print('🔔 Notifications ${enabled ? 'enabled' : 'disabled'}');
    } catch (e) {
      print('❌ Error toggling notifications: $e');
    }
  }

  /// Toggle breaking news notifications
  Future<void> toggleBreakingNews(bool enabled) async {
    try {
      _breakingNewsEnabled = enabled;

      if (_isNotificationsEnabled) {
        if (enabled) {
          await _notificationService.subscribeToTopic('breaking_news');
        } else {
          await _notificationService.unsubscribeFromTopic('breaking_news');
        }
      }

      // Save setting
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('breaking_news_enabled', enabled);

      notifyListeners();
      print(
        '📰 Breaking news notifications ${enabled ? 'enabled' : 'disabled'}',
      );
    } catch (e) {
      print('❌ Error toggling breaking news: $e');
    }
  }

  /// Toggle general news notifications
  Future<void> toggleGeneralNews(bool enabled) async {
    try {
      _generalNewsEnabled = enabled;

      if (_isNotificationsEnabled) {
        if (enabled) {
          await _notificationService.subscribeToTopic('general_news');
        } else {
          await _notificationService.unsubscribeFromTopic('general_news');
        }
      }

      // Save setting
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('general_news_enabled', enabled);

      notifyListeners();
      print(
        '📢 General news notifications ${enabled ? 'enabled' : 'disabled'}',
      );
    } catch (e) {
      print('❌ Error toggling general news: $e');
    }
  }

  /// Toggle category notifications
  Future<void> toggleCategoryNotification(String category, bool enabled) async {
    try {
      if (!_availableCategories.contains(category)) {
        print('❌ Invalid category: $category');
        return;
      }

      _categoryNotifications[category] = enabled;

      if (_isNotificationsEnabled) {
        if (enabled) {
          await _notificationService.subscribeToTopic('category_$category');
        } else {
          await _notificationService.unsubscribeFromTopic('category_$category');
        }
      }

      // Save setting
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('category_${category}_enabled', enabled);

      notifyListeners();
      print(
        '📂 Category $category notifications ${enabled ? 'enabled' : 'disabled'}',
      );
    } catch (e) {
      print('❌ Error toggling category notification: $e');
    }
  }

  /// Unsubscribe from all topics
  Future<void> _unsubscribeFromAllTopics() async {
    try {
      await _notificationService.unsubscribeFromTopic('breaking_news');
      await _notificationService.unsubscribeFromTopic('general_news');

      for (String category in _availableCategories) {
        await _notificationService.unsubscribeFromTopic('category_$category');
      }

      print('🚫 Unsubscribed from all topics');
    } catch (e) {
      print('❌ Error unsubscribing from topics: $e');
    }
  }

  /// Check if a specific category is enabled
  bool isCategoryEnabled(String category) {
    return _categoryNotifications[category] ?? true;
  }

  /// Get enabled categories count
  int get enabledCategoriesCount {
    return _categoryNotifications.values.where((enabled) => enabled).length;
  }

  /// Check if device supports notifications
  Future<bool> checkNotificationPermissions() async {
    return await _notificationService.areNotificationsEnabled();
  }

  /// Refresh FCM token
  Future<void> refreshToken() async {
    try {
      await _notificationService.initialize();
      notifyListeners();
      print('🔄 FCM token refreshed');
    } catch (e) {
      print('❌ Error refreshing token: $e');
    }
  }

  /// Get notification summary for display
  String getNotificationSummary() {
    if (!_isNotificationsEnabled) {
      return 'Notifikasi dinonaktifkan';
    }

    List<String> enabled = [];
    if (_breakingNewsEnabled) enabled.add('Breaking News');
    if (_generalNewsEnabled) enabled.add('Berita Umum');

    final enabledCats = enabledCategoriesCount;
    if (enabledCats > 0) {
      enabled.add('$enabledCats Kategori');
    }

    return enabled.isEmpty ? 'Tidak ada notifikasi aktif' : enabled.join(', ');
  }
}
