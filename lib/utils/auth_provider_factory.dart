import 'package:provider/provider.dart';
import '../config/app_config.dart';
import '../providers/base_auth_provider.dart';
import '../providers/enhanced_auth_provider.dart';
import '../providers/auth_provider.dart';

class AuthProviderFactory {
  /// Create the appropriate authentication provider based on the platform
  static ChangeNotifierProvider<BaseAuthProvider> createAuthProvider() {
    if (AppConfig.useFirebaseAuth) {
      // Use Enhanced Auth Provider - Email/Password + Native Google Sign-In UI
      return ChangeNotifierProvider<BaseAuthProvider>(
        create: (context) => EnhancedAuthProvider(),
      );
    } else if (AppConfig.useMockAuth) {
      // Use Original Auth Provider
      return ChangeNotifierProvider<BaseAuthProvider>(
        create: (context) => AuthProvider(),
      );
    } else {
      // Fallback to Enhanced Auth Provider
      return ChangeNotifierProvider<BaseAuthProvider>(
        create: (context) => EnhancedAuthProvider(),
      );
    }
  }

  /// Get the type of authentication provider being used
  static String getProviderType() {
    return AppConfig.authProviderType;
  }

  /// Check if current platform supports Firebase features
  static bool supportsFirebase() {
    return AppConfig.useFirebaseAuth;
  }

  /// Check if current platform supports Google Sign-In
  static bool supportsGoogleSignIn() {
    return AppConfig.enableGoogleSignIn;
  }

  /// Check if current platform supports Push Notifications
  static bool supportsPushNotifications() {
    return AppConfig.enablePushNotifications;
  }
}
