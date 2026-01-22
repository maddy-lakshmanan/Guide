# Guided - Multi-Platform Flutter Application

A production-grade, enterprise-level Flutter application with clean architecture, implementing user authentication, Hive local storage, Riverpod state management, cross-platform attention monitoring with native implementations, and NLU (Natural Language Understanding) capabilities.

## Features

- ✅ **Clean Architecture** - Separation of concerns with presentation, domain, and data layers
- ✅ **User Authentication** - Login system with multi-user support
- ✅ **Offline-First** - Hive local storage for user profiles, lesson progress, and content caching
- ✅ **State Management** - Riverpod with proper state notifiers
- ✅ **Attention Monitoring** - Real-time camera-based attention tracking
- ✅ **NLU Processing** - Natural language understanding for voice/text commands
- ✅ **Multi-Platform** - iOS, macOS, Android, Windows, and Web support
- ✅ **Comprehensive Logging** - Structured logging with PII protection
- ✅ **Theme Support** - Light, dark, and system themes
- ✅ **Responsive Design** - Adaptive UI for all screen sizes

## Project Structure

```
lib/
├── core/
│   ├── constants/          # App and Hive constants
│   ├── error/              # Exceptions and failures
│   ├── platform/           # Platform detection and channel management
│   ├── theme/              # App theming
│   └── utils/              # Utilities (logger, etc.)
├── features/
│   ├── auth/               # Authentication feature
│   │   ├── data/           # Data sources, models, repositories
│   │   ├── domain/         # Entities, repositories, use cases
│   │   └── presentation/   # Pages, widgets, providers
│   ├── learning/           # Learning and progress tracking
│   ├── attention_monitoring/ # Attention monitoring feature
│   └── nlu/                # NLU processing feature
├── providers.dart          # Global Riverpod providers
└── main.dart              # App entry point
```

## Getting Started

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- Platform-specific requirements:
  - **iOS/macOS**: Xcode 14+
  - **Android**: Android Studio, SDK 21+
  - **Windows**: Visual Studio 2022 with C++ workload
  - **Web**: Modern browser

### Installation

1. **Clone the repository**
   ```bash
   cd Guide
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate code (Hive adapters)**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**
   ```bash
   # iOS
   flutter run -d ios

   # Android
   flutter run -d android

   # macOS
   flutter run -d macos

   # Windows
   flutter run -d windows

   # Web
   flutter run -d chrome
   ```

## Demo Credentials

For testing purposes, use these credentials:
- **Username**: `maddy`
- **Password**: `pass`

## Data Structure

### State (In-Memory - Riverpod)

- **UserSession**: userId, userName, selectedLanguage, isLoggedIn, attentionStatus, activeNLUModel
- **CurrentActivity**: lessonId, contentType, progress
- **AppSettings**: themeMode, notificationsEnabled, audioVolume

### Offline Storage (Hive)

- **userProfilesBox**: User profile data (TypeId: 0)
- **lessonProgressBox**: Learning progress (TypeId: 1)
- **offlineContentBox**: Cached content (TypeId: 2)
- **appConfigBox**: App configuration

## Platform-Specific Implementation

### iOS/macOS (Swift)

- Camera access via AVFoundation
- Face detection via Vision framework
- Speech recognition via Speech framework
- NLU via CoreML

### Android (Kotlin)

- Camera access via CameraX
- Face detection via ML Kit
- Speech recognition via Android Speech API
- NLU via TensorFlow Lite

### Windows (C++)

- Camera via Windows Media Foundation
- Face detection via OpenCV
- Speech via Windows Speech API
- NLU via ONNX Runtime

### Web (Dart/JS)

- Camera via MediaDevices API
- Face detection via TensorFlow.js
- Speech via Web Speech API
- NLU via TensorFlow.js

## Logging

The app uses structured logging with automatic PII masking:

- userId: Shows first 2 + *** + last 3 characters
- sessionId: Shows *** + last 6 characters
- Passwords, tokens, and secrets are never logged

## Feature Flags

Feature flags are stored in the `appConfigBox` and can be configured:

- `logging_enabled`
- `attention_monitoring_enabled`
- `nlu_voice_enabled`
- `nlu_text_enabled`
- `multi_user_enabled`
- `offline_mode_enabled`
- And more...

## Architecture

The app follows **Clean Architecture** principles:

1. **Presentation Layer**: UI components, pages, widgets, providers
2. **Domain Layer**: Business logic, entities, repository interfaces, use cases
3. **Data Layer**: Data sources, repository implementations, models

## Contributing

1. Follow the existing code structure
2. Write tests for new features
3. Update documentation
4. Follow Dart/Flutter style guide
5. Use conventional commits

## License

This project is proprietary software developed for Guided.

## Support

For issues or questions, contact the development team.

---

**Built with ❤️ using Flutter**
