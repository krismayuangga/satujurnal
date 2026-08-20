// This is a basic Flutter widget test.

import 'package:flutter_test/flutter_test.dart';
import 'package:satujurnal_app/main.dart';
import 'package:satujurnal_app/providers/theme_provider.dart';
import 'package:satujurnal_app/providers/notification_provider.dart';
import 'package:satujurnal_app/providers/notification_inbox_provider.dart';

void main() {
  testWidgets('App starts successfully', (WidgetTester tester) async {
    // Create providers for testing
    final themeProvider = ThemeProvider();
    final notificationProvider = NotificationProvider();
    final notificationInboxProvider = NotificationInboxProvider();
    await themeProvider.initializeTheme();

    // Build our app and trigger a frame.
    await tester.pumpWidget(
      SatujurnalApp(
        themeProvider: themeProvider,
        notificationProvider: notificationProvider,
        notificationInboxProvider: notificationInboxProvider,
      ),
    );

    // Verify that the app starts with the splash screen
    expect(find.byType(SatujurnalApp), findsOneWidget);
  });
}
