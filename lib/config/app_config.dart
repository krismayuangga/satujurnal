import 'dart:io';
import 'package:flutter/foundation.dart';

class AppConfig {
  // Firebase configuration
  static const String firebaseProjectId = 'satujurnal-news-app';
  static const String firebaseApiKey =
      'AIzaSyCLbhzUDBp5s9AXZaUVnEFz2cXdNJF5DJY';

  // WordPress API configuration
  static const String wordpressBaseUrl = 'https://satujurnal.com/wp-json/wp/v2';
  static const String newsApiUrl = 'https://satujurnal.com/wp-json/wp/v2/posts';

  // App configuration
  static const String appName = 'Satujurnal';
  static const String appVersion = '1.0.0';

  // Feature flags
  static bool get useFirebaseAuth =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);
  static bool get useMockAuth =>
      kIsWeb || Platform.isWindows || Platform.isLinux || Platform.isMacOS;
  static bool get enablePushNotifications =>
      Platform.isAndroid || Platform.isIOS;
  static bool get enableGoogleSignIn => Platform.isAndroid || Platform.isIOS;

  // Debug settings
  static bool get isDebugMode => kDebugMode;
  static bool get enableVerboseLogging => kDebugMode;

  // Cache settings
  static const Duration cacheExpiration = Duration(hours: 1);
  static const int maxCacheSize = 100; // Number of articles to cache

  // Network settings
  static const Duration requestTimeout = Duration(seconds: 30);
  static const int maxRetries = 3;

  // UI settings
  static const int articlesPerPage = 20;
  static const double defaultImageAspectRatio = 16 / 9;

  // Platform specific paths
  static String get platformName {
    if (kIsWeb) return 'web';
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    if (Platform.isWindows) return 'windows';
    if (Platform.isLinux) return 'linux';
    if (Platform.isMacOS) return 'macos';
    return 'unknown';
  }

  // Authentication provider selection
  static String get authProviderType {
    if (useFirebaseAuth) return 'firebase';
    if (useMockAuth) return 'mock';
    return 'none';
  }

  // Get appropriate user agent string
  static String get userAgent => 'SatujurnalApp/$appVersion ($platformName)';

  // Development/testing flags
  static bool get allowHttpTraffic => kDebugMode;
  static bool get skipSslVerification => false; // Never skip in production

  // Performance settings
  static bool get enableImageCaching => true;
  static bool get enableLazyLoading => true;
  static bool get enableAnalytics => !kDebugMode; // Only in release mode
}
