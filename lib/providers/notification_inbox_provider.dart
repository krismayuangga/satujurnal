import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/notification_model.dart';

class NotificationInboxProvider extends ChangeNotifier {
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;

  // Getter untuk unread count
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  // Getter untuk notifications berdasarkan kategori
  List<NotificationModel> get breakingNews =>
      _notifications.where((n) => n.category == 'breaking_news').toList();

  List<NotificationModel> get unreadNotifications =>
      _notifications.where((n) => !n.isRead).toList();

  List<NotificationModel> get todayNotifications {
    final today = DateTime.now();
    return _notifications
        .where(
          (n) =>
              n.timestamp.year == today.year &&
              n.timestamp.month == today.month &&
              n.timestamp.day == today.day,
        )
        .toList();
  }

  // Initialize dan load notifications dari storage
  Future<void> initializeInbox() async {
    print('📥 Initializing Notification Inbox...');
    _isLoading = true;
    notifyListeners();

    try {
      await _loadNotifications();
      print(
        '📥 Notification Inbox loaded: ${_notifications.length} notifications',
      );
    } catch (e) {
      print('❌ Error loading notifications: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load notifications dari SharedPreferences
  Future<void> _loadNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = prefs.getStringList('notifications') ?? [];

      _notifications = notificationsJson
          .map((json) => NotificationModel.fromMap(jsonDecode(json)))
          .toList();

      // Sort by timestamp (newest first)
      _notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      print('📥 Loaded ${_notifications.length} notifications from storage');
    } catch (e) {
      print('❌ Error loading notifications: $e');
      _notifications = [];
    }
  }

  // Save notifications ke SharedPreferences
  Future<void> _saveNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = _notifications
          .map((notification) => jsonEncode(notification.toMap()))
          .toList();

      await prefs.setStringList('notifications', notificationsJson);
      print('💾 Saved ${_notifications.length} notifications to storage');
    } catch (e) {
      print('❌ Error saving notifications: $e');
    }
  }

  // Add new notification (dari FCM)
  Future<void> addNotification(NotificationModel notification) async {
    print('📨 Adding new notification: ${notification.title}');

    // Check if notification already exists
    if (_notifications.any((n) => n.id == notification.id)) {
      print('⚠️ Notification already exists: ${notification.id}');
      return;
    }

    _notifications.insert(0, notification); // Add to beginning
    await _saveNotifications();
    notifyListeners();

    print('✅ Notification added successfully');
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    print('👁️ Marking notification as read: $notificationId');

    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      await _saveNotifications();
      notifyListeners();
      print('✅ Notification marked as read');
    }
  }

  // Mark notification as unread
  Future<void> markAsUnread(String notificationId) async {
    print('📬 Marking notification as unread: $notificationId');

    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: false);
      await _saveNotifications();
      notifyListeners();
      print('✅ Notification marked as unread');
    }
  }

  // Mark all notifications as read
  Future<void> markAllAsRead() async {
    print('👁️ Marking all notifications as read...');

    bool hasChanges = false;
    for (int i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
        hasChanges = true;
      }
    }

    if (hasChanges) {
      await _saveNotifications();
      notifyListeners();
      print('✅ All notifications marked as read');
    }
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    print('🗑️ Deleting notification: $notificationId');

    _notifications.removeWhere((n) => n.id == notificationId);
    await _saveNotifications();
    notifyListeners();

    print('✅ Notification deleted');
  }

  // Delete all notifications
  Future<void> deleteAllNotifications() async {
    print('🗑️ Deleting all notifications...');

    _notifications.clear();
    await _saveNotifications();
    notifyListeners();

    print('✅ All notifications deleted');
  }

  // Delete read notifications
  Future<void> deleteReadNotifications() async {
    print('🗑️ Deleting read notifications...');

    final beforeCount = _notifications.length;
    _notifications.removeWhere((n) => n.isRead);
    final afterCount = _notifications.length;

    if (beforeCount != afterCount) {
      await _saveNotifications();
      notifyListeners();
      print('✅ Deleted ${beforeCount - afterCount} read notifications');
    }
  }

  // Get notifications by category
  List<NotificationModel> getNotificationsByCategory(String category) {
    return _notifications.where((n) => n.category == category).toList();
  }

  // Search notifications
  List<NotificationModel> searchNotifications(String query) {
    if (query.isEmpty) return _notifications;

    final lowercaseQuery = query.toLowerCase();
    return _notifications
        .where(
          (n) =>
              n.title.toLowerCase().contains(lowercaseQuery) ||
              n.body.toLowerCase().contains(lowercaseQuery),
        )
        .toList();
  }

  // Get notification by ID
  NotificationModel? getNotificationById(String id) {
    try {
      return _notifications.firstWhere((n) => n.id == id);
    } catch (e) {
      return null;
    }
  }

  // Clear error state atau refresh
  Future<void> refresh() async {
    await _loadNotifications();
    notifyListeners();
  }
}
