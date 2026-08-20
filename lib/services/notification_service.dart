import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/notification_inbox_provider.dart';
import '../models/notification_model.dart';

/// Service untuk mengelola Firebase Cloud Messaging dan Local Notifications
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;
  String? _fcmToken;
  NotificationInboxProvider? _inboxProvider;

  /// Initialize notification service
  Future<void> initialize({NotificationInboxProvider? inboxProvider}) async {
    if (_isInitialized) return;

    _inboxProvider = inboxProvider;
    print('🔔 Initializing Notification Service...');

    try {
      // Request permission untuk notifications
      await _requestPermission();

      // Initialize local notifications
      await _initializeLocalNotifications();

      // Get FCM token
      await _getFCMToken();

      // Setup message handlers
      _setupMessageHandlers();

      _isInitialized = true;
      print('✅ Notification Service initialized successfully');
    } catch (e) {
      print('❌ Error initializing Notification Service: $e');
    }
  }

  /// Request notification permissions
  Future<void> _requestPermission() async {
    print('📱 Requesting notification permissions...');

    final settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('✅ Notification permissions granted');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      print('⚠️ Provisional notification permissions granted');
    } else {
      print('❌ Notification permissions denied');
    }
  }

  /// Initialize local notifications
  Future<void> _initializeLocalNotifications() async {
    print('📲 Initializing local notifications...');

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/launcher_icon',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create notification channels untuk Android
    if (Platform.isAndroid) {
      await _createNotificationChannels();
    }
  }

  /// Create notification channels untuk Android
  Future<void> _createNotificationChannels() async {
    print('📢 Creating notification channels...');

    // Breaking News Channel
    const breakingNewsChannel = AndroidNotificationChannel(
      'breaking_news',
      'Breaking News',
      description: 'Berita terbaru dan urgent dari Satujurnal',
      importance: Importance.high,
      sound: RawResourceAndroidNotificationSound('notification_sound'),
    );

    // General News Channel
    const generalNewsChannel = AndroidNotificationChannel(
      'general_news',
      'General News',
      description: 'Berita umum dari Satujurnal',
      importance: Importance.defaultImportance,
    );

    // Category News Channel
    const categoryNewsChannel = AndroidNotificationChannel(
      'category_news',
      'Category News',
      description: 'Berita berdasarkan kategori pilihan',
      importance: Importance.defaultImportance,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(breakingNewsChannel);

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(generalNewsChannel);

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(categoryNewsChannel);
  }

  /// Get FCM token
  Future<String?> _getFCMToken() async {
    try {
      _fcmToken = await _firebaseMessaging.getToken();
      print('🔑 FCM Token: $_fcmToken');

      // Save token to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      if (_fcmToken != null) {
        await prefs.setString('fcm_token', _fcmToken!);
      }

      return _fcmToken;
    } catch (e) {
      print('❌ Error getting FCM token: $e');
      return null;
    }
  }

  /// Setup message handlers
  void _setupMessageHandlers() {
    print('🎯 Setting up message handlers...');

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle background message taps
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

    // Handle when app is opened from terminated state
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        _handleMessageOpenedApp(message);
      }
    });

    // Listen to token refresh
    _firebaseMessaging.onTokenRefresh.listen((token) {
      print('🔄 FCM Token refreshed: $token');
      _fcmToken = token;
      _saveFCMToken(token);
    });
  }

  /// Handle foreground messages
  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    print('📨 Foreground message received: ${message.notification?.title}');

    // Save to inbox
    await _saveNotificationToInbox(message);

    // Show local notification when app is in foreground
    await _showLocalNotification(message);
  }

  /// Handle message when app is opened from notification
  Future<void> _handleMessageOpenedApp(RemoteMessage message) async {
    print('🚀 App opened from notification: ${message.notification?.title}');

    // Save to inbox if not already saved
    await _saveNotificationToInbox(message);

    // TODO: Navigate to specific article if articleId exists
    if (message.data['articleId'] != null) {
      print('📰 Navigating to article: ${message.data['articleId']}');
    }
  }

  /// Save notification to inbox
  Future<void> _saveNotificationToInbox(RemoteMessage message) async {
    if (_inboxProvider == null) {
      print('⚠️ Inbox provider not set, skipping save');
      return;
    }

    try {
      final notification = NotificationModel(
        id:
            message.messageId ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        title: message.notification?.title ?? 'Notifikasi Baru',
        body: message.notification?.body ?? '',
        category: message.data['category'] ?? 'general_news',
        timestamp: DateTime.now(),
        isRead: false,
        articleId: message.data['articleId'],
        imageUrl:
            message.notification?.android?.imageUrl ?? message.data['imageUrl'],
        data: message.data,
      );

      await _inboxProvider!.addNotification(notification);
      print('✅ Notification saved to inbox: ${notification.title}');
    } catch (e) {
      print('❌ Error saving notification to inbox: $e');
    }
  }

  /// Show local notification
  Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    // Determine channel based on message type
    String channelId = 'general_news';
    String channelName = 'General News';
    String channelDescription = 'Berita umum dari Satujurnal';
    Importance importance = Importance.defaultImportance;

    if (message.data['type'] == 'breaking') {
      channelId = 'breaking_news';
      channelName = 'Breaking News';
      channelDescription = 'Berita terbaru dan urgent dari Satujurnal';
      importance = Importance.high;
    } else if (message.data['category'] != null) {
      channelId = 'category_news';
      channelName = 'Category News';
      channelDescription = 'Berita berdasarkan kategori pilihan';
    }

    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: importance,
      priority: Priority.high,
      showWhen: true,
      icon: '@mipmap/launcher_icon',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      notification.title,
      notification.body,
      details,
      payload: message.data['articleId'],
    );
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    print('📱 Notification tapped: ${response.payload}');

    if (response.payload != null) {
      // TODO: Navigate to article detail screen
      print('📰 Navigate to article: ${response.payload}');
    }
  }

  /// Save FCM token
  Future<void> _saveFCMToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('fcm_token', token);
      print('💾 FCM Token saved');
    } catch (e) {
      print('❌ Error saving FCM token: $e');
    }
  }

  /// Get saved FCM token
  Future<String?> getSavedFCMToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('fcm_token');
    } catch (e) {
      print('❌ Error getting saved FCM token: $e');
      return null;
    }
  }

  /// Subscribe to topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
      print('✅ Subscribed to topic: $topic');
    } catch (e) {
      print('❌ Error subscribing to topic $topic: $e');
    }
  }

  /// Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
      print('✅ Unsubscribed from topic: $topic');
    } catch (e) {
      print('❌ Error unsubscribing from topic $topic: $e');
    }
  }

  /// Check if notifications are enabled
  Future<bool> areNotificationsEnabled() async {
    final settings = await _firebaseMessaging.getNotificationSettings();
    return settings.authorizationStatus == AuthorizationStatus.authorized;
  }

  /// Get current FCM token
  String? get fcmToken => _fcmToken;

  /// Check if service is initialized
  bool get isInitialized => _isInitialized;
}

/// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('🔔 Background message received: ${message.notification?.title}');
  // Handle background message here if needed
}
