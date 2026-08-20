#!/bin/bash

# Satujurnal App - Testing Script
# Script untuk testing aplikasi secara otomatis

echo "🚀 Satujurnal App Testing Script"
echo "================================="

# Check Flutter installation
echo "📱 Checking Flutter installation..."
flutter --version

# Navigate to app directory
cd satujurnal_app

# Get dependencies
echo "📦 Installing dependencies..."
flutter pub get

# Run static analysis
echo "🔍 Running static analysis..."
flutter analyze

# Run tests
echo "🧪 Running unit tests..."
flutter test

# Check for connected devices
echo "📱 Checking connected devices..."
flutter devices

# Build debug APK
echo "🔨 Building debug APK..."
flutter build apk --debug

# Build release APK
echo "🎯 Building release APK..."
flutter build apk --release

echo ""
echo "✅ Testing completed!"
echo "📱 APK files are located in: build/app/outputs/flutter-apk/"
echo ""
echo "Debug APK: app-debug.apk"
echo "Release APK: app-release.apk"
echo ""
echo "🔧 Next steps:"
echo "1. Install on device: flutter install"
echo "2. Test on device: adb install build/app/outputs/flutter-apk/app-release.apk"
echo "3. Upload to Google Play Console"
