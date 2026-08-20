@echo off
REM Satujurnal App - Testing Script for Windows
REM Script untuk testing aplikasi secara otomatis

echo 🚀 Satujurnal App Testing Script
echo =================================

REM Check Flutter installation
echo 📱 Checking Flutter installation...
flutter --version

REM Navigate to app directory
cd satujurnal_app

REM Get dependencies
echo 📦 Installing dependencies...
flutter pub get

REM Run static analysis
echo 🔍 Running static analysis...
flutter analyze

REM Run tests
echo 🧪 Running unit tests...
flutter test

REM Check for connected devices
echo 📱 Checking connected devices...
flutter devices

REM Build debug APK
echo 🔨 Building debug APK...
flutter build apk --debug

REM Build release APK
echo 🎯 Building release APK...
flutter build apk --release

echo.
echo ✅ Testing completed!
echo 📱 APK files are located in: build\app\outputs\flutter-apk\
echo.
echo Debug APK: app-debug.apk
echo Release APK: app-release.apk
echo.
echo 🔧 Next steps:
echo 1. Install on device: flutter install
echo 2. Test on device: adb install build\app\outputs\flutter-apk\app-release.apk
echo 3. Upload to Google Play Console

pause
