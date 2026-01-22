# Quick Setup Guide - Guided Flutter App

## Prerequisites Checklist

- [ ] Flutter SDK 3.0.0+ installed
- [ ] Dart SDK 3.0.0+ installed  
- [ ] IDE (VS Code or Android Studio) configured
- [ ] For iOS: Xcode 14+ installed
- [ ] For Android: Android Studio with SDK installed
- [ ] For Web: Chrome or Edge browser

## Setup Steps

### 1. Verify Flutter Installation

```bash
flutter doctor
```

Make sure all checkmarks are green for your target platforms.

### 2. Navigate to Project

```bash
cd /Users/madhanlakshmanan/Guide
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Generate Code (IMPORTANT!)

This generates the Hive adapter files (`.g.dart`):

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

**Expected output**: Should generate:
- `lib/features/auth/data/models/user_profile_model.g.dart`
- `lib/features/learning/data/models/lesson_progress_model.g.dart`
- `lib/features/learning/data/models/offline_content_model.g.dart`

### 5. Run the App

#### iOS Simulator
```bash
flutter run -d ios
```

#### Android Emulator
```bash
flutter run -d android
```

#### Chrome (Web)
```bash
flutter run -d chrome
```

#### macOS Desktop
```bash
flutter run -d macos
```

## Testing the App

### Login
1. App opens to login screen
2. Use demo credentials:
   - **Username**: `maddy`
   - **Password**: `pass`
3. Click "Login"

### Monitoring Page
1. After login, you'll see the monitoring page
2. Click "Start" to begin attention monitoring
3. Grant camera and microphone permissions when prompted
4. Observe real-time attention scores

## Troubleshooting

### Issue: Build runner fails

**Solution:**
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### Issue: iOS build fails with permissions

**Solution:**
- Check `ios/Runner/Info.plist` has camera/microphone descriptions
- Run `pod install` in ios/ directory:
```bash
cd ios
pod install
cd ..
```

### Issue: Android permissions not working

**Solution:**
- Verify `android/app/src/main/AndroidManifest.xml` has required permissions
- Try uninstalling and reinstalling the app

### Issue: Hive box errors

**Solution:**
```bash
# Clear Hive boxes
flutter clean
# Rebuild
flutter pub get
flutter run
```

### Issue: Platform channel not responding

**Solution:**
- The native implementations are basic stubs for iOS/Android
- They send mock data every second
- For production, implement full camera/ML integration

## Development Tips

### Hot Reload
Press `r` in terminal while app is running

### Hot Restart
Press `R` in terminal while app is running

### View Logs
```bash
flutter logs
```

### Run Tests
```bash
flutter test
```

### Analyze Code
```bash
flutter analyze
```

## Project Structure Quick Reference

```
lib/
├── main.dart                    # App entry point
├── providers.dart               # All Riverpod providers
├── core/                        # Core utilities
│   ├── constants/              # Constants
│   ├── error/                  # Error handling
│   ├── platform/               # Platform channels
│   ├── theme/                  # App theming
│   └── utils/                  # Utilities
└── features/                    # Feature modules
    ├── auth/                   # Authentication
    ├── learning/               # Learning & progress
    ├── attention_monitoring/   # Attention tracking
    └── nlu/                    # NLU processing
```

## Key Files to Know

- `lib/main.dart` - App initialization
- `lib/providers.dart` - All state providers
- `lib/features/auth/presentation/pages/login_page.dart` - Login UI
- `lib/features/attention_monitoring/presentation/pages/monitoring_page.dart` - Main app page
- `lib/core/utils/logger.dart` - Logging utility
- `ios/Runner/GuidedPlatformPlugin.swift` - iOS native code
- `android/app/src/main/kotlin/com/guided/app/GuidedPlatformPlugin.kt` - Android native code

## What Works Right Now

✅ Login with demo user
✅ Navigate to monitoring page
✅ Start/stop monitoring
✅ View attention scores (mock data on iOS/Android)
✅ See user session info
✅ Theme switching (light/dark/system)
✅ Logout

## What Needs Full Implementation

🚧 Real camera integration (iOS/Android have stubs)
🚧 Real face detection ML models
🚧 Real NLU processing
🚧 Lesson progress tracking
🚧 Content caching
🚧 macOS/Windows/Web native implementations
🚧 Settings page
🚧 Additional screens

## Demo User Data

The app automatically seeds a demo user on first run:

```dart
{
  userId: "maddy",
  userName: "Maddy",
  dateOfBirth: "2010-01-01T00:00:00.000Z",
  gradeLevel: 5,
  preferredLanguage: "en",
  learningGoals: ["improve reading", "basic math", "science exploration"]
}
```

## Next Development Steps

1. Implement repositories and data sources
2. Add real camera integration
3. Integrate ML models for face detection
4. Add more UI pages
5. Implement lesson system
6. Add tests
7. Configure Firebase

## Support

If you encounter issues:
1. Check `IMPLEMENTATION_SUMMARY.md` for details
2. Review Flutter doctor output
3. Check platform-specific requirements
4. Verify all dependencies are installed

---

**Happy coding! 🚀**
