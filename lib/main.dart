import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'config/app_config.dart';
import 'providers/news_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/notification_inbox_provider.dart';
import 'services/notification_service.dart';
import 'utils/auth_provider_factory.dart';
// ...existing code...
import 'screens/main_app.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase only if platform supports it
  if (AppConfig.useFirebaseAuth) {
    try {
      await Firebase.initializeApp();
      print('Firebase initialized successfully');

      // Set background message handler
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    } catch (e) {
      print('Firebase initialization failed: $e');
      print('Falling back to mock authentication');
    }
  } else {
    print('Using mock authentication for ${AppConfig.platformName}');
  }

  // Initialize theme provider
  final themeProvider = ThemeProvider();
  await themeProvider.initializeTheme();

  // Buat instance provider, tapi inisialisasi di background agar UI lebih cepat tampil
  final notificationProvider = NotificationProvider();
  final notificationInboxProvider = NotificationInboxProvider();

  runApp(
    SatujurnalApp(
      themeProvider: themeProvider,
      notificationProvider: notificationProvider,
      notificationInboxProvider: notificationInboxProvider,
    ),
  );

  // Inisialisasi provider dan service di background
  Future.microtask(() async {
    await notificationProvider.initialize();
    await notificationInboxProvider.initializeInbox();
    await NotificationService().initialize(
      inboxProvider: notificationInboxProvider,
    );
  });
}

class SatujurnalApp extends StatelessWidget {
  final ThemeProvider themeProvider;
  final NotificationProvider notificationProvider;
  final NotificationInboxProvider notificationInboxProvider;

  const SatujurnalApp({
    super.key,
    required this.themeProvider,
    required this.notificationProvider,
    required this.notificationInboxProvider,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NewsProvider()),
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: notificationProvider),
        ChangeNotifierProvider.value(value: notificationInboxProvider),
        AuthProviderFactory.createAuthProvider(),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'SatuJurnal',
            debugShowCheckedModeBanner: false,
            themeMode: themeProvider.themeMode,
            theme: ThemeProvider.lightTheme.copyWith(
              textTheme: GoogleFonts.poppinsTextTheme(
                ThemeProvider.lightTheme.textTheme,
              ),
            ),
            darkTheme: ThemeProvider.darkTheme.copyWith(
              textTheme: GoogleFonts.poppinsTextTheme(
                ThemeProvider.darkTheme.textTheme,
              ),
            ),
            initialRoute: '/splash',
            routes: {
              '/splash': (context) => const SplashScreen(),
              '/home': (context) => const MainApp(),
            },
          );
        },
      ),
    );
  }
}
