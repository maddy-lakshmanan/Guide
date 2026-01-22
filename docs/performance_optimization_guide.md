# Performance Optimization Guide

## Overview

This guide provides comprehensive strategies for optimizing the Guided app's performance across Android, iOS, and Web platforms.

**Performance Targets:**
- App Size: < 50 MB (Android APK), < 100 MB (iOS IPA)
- Startup Time: < 2 seconds (cold start), < 1 second (warm start)
- Memory Usage: < 150 MB peak during normal operation
- Frame Rate: Consistent 60 FPS (16.67ms per frame)
- Network: < 2 seconds for API responses

---

## 1. App Size Optimization

### Android APK/AAB Optimization

#### Split APKs by ABI
```bash
# Generate separate APKs for different CPU architectures
flutter build apk --split-per-abi --release

# Results in smaller downloads:
# - app-armeabi-v7a-release.apk (~20-25 MB)
# - app-arm64-v8a-release.apk (~22-27 MB)
# - app-x86_64-release.apk (~23-28 MB)
```

#### Enable R8 Full Mode

In `android/gradle.properties`:
```properties
# Enable R8 full mode for maximum code shrinking
android.enableR8.fullMode=true

# Enable resource shrinking
android.enableResourceOptimizations=true
```

#### Remove Unused Resources

In `android/app/build.gradle`:
```groovy
android {
    buildTypes {
        release {
            shrinkResources true
            minifyEnabled true
        }
    }
}
```

#### Use WebP Images
```bash
# Convert PNG/JPG to WebP (50-90% smaller)
cwebp -q 80 input.png -o output.webp

# For all images:
find assets/images -name "*.png" -exec sh -c '
    cwebp -q 80 "$1" -o "${1%.png}.webp"
' _ {} \;
```

### iOS IPA Optimization

#### Enable App Thinning
App thinning is automatic when uploading to App Store Connect. Ensure:
- Use asset catalogs for images
- Mark on-demand resources appropriately
- Use vector assets where possible

#### Optimize Assets
```bash
# Install ImageOptim (macOS)
brew install imageoptim-cli

# Optimize images
imageoptim assets/images/**/*.png
```

#### Reduce Framework Sizes
In `ios/Podfile`:
```ruby
post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      # Enable bitcode (if supported)
      config.build_settings['ENABLE_BITCODE'] = 'YES'
      
      # Strip debug symbols in release
      config.build_settings['STRIP_INSTALLED_PRODUCT'] = 'YES'
      config.build_settings['COPY_PHASE_STRIP'] = 'YES'
      config.build_settings['STRIP_STYLE'] = 'non-global'
    end
  end
end
```

### Web Build Optimization

#### Use CanvasKit Renderer with Caching
```bash
flutter build web --release \
  --web-renderer canvaskit \
  --pwa-strategy offline-first
```

#### Enable Compression
Configure your web server (nginx example):
```nginx
gzip on;
gzip_vary on;
gzip_min_length 1024;
gzip_types text/plain text/css application/json application/javascript text/xml application/xml application/xml+rss text/javascript application/wasm;

# Brotli compression (better than gzip)
brotli on;
brotli_types text/plain text/css application/json application/javascript text/xml application/xml application/xml+rss text/javascript application/wasm;
```

#### Code Splitting (Coming in Future Flutter Versions)
```dart
// Use deferred loading for heavy features
import 'package:guided/features/teacher_portal.dart' deferred as teacher;

void openTeacherPortal() async {
  await teacher.loadLibrary();
  teacher.showPortal();
}
```

---

## 2. Startup Time Optimization

### Lazy Initialization

**Before (Slow):**
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // All initialized upfront - SLOW!
  await Firebase.initializeApp();
  await HiveService.init();
  await setupLocator();
  await loadUserProfile();
  await cacheAssets();
  
  runApp(MyApp());
}
```

**After (Fast):**
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Only critical services initialized
  await Firebase.initializeApp();
  
  runApp(MyApp());
  
  // Non-critical services initialized after first frame
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _initializeNonCriticalServices();
  });
}

Future<void> _initializeNonCriticalServices() async {
  await HiveService.init();
  await setupLocator();
  await loadUserProfile();
  // Asset caching happens in background
  unawaited(cacheAssets());
}
```

### Optimize Firebase Initialization

```dart
// Initialize Firebase with minimal features first
Future<void> initializeFirebase() async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Only enable Crashlytics in production
  if (EnvironmentConfig.current.isProduction) {
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
  }
  
  // Defer Analytics initialization
  Future.delayed(Duration(seconds: 5), () {
    FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
  });
}
```

### Splash Screen Optimization

Update `ios/Runner/Info.plist`:
```xml
<key>UILaunchStoryboardName</key>
<string>LaunchScreen</string>
```

Update `android/app/src/main/res/values/styles.xml`:
```xml
<style name="LaunchTheme" parent="@android:style/Theme.Light.NoTitleBar">
    <item name="android:windowBackground">@drawable/launch_background</item>
    <item name="android:windowNoTitle">true</item>
    <item name="android:windowFullscreen">false</item>
    <item name="android:windowDrawsSystemBarBackgrounds">true</item>
</style>
```

---

## 3. Memory Optimization

### Image Caching Strategy

```dart
// Use cached_network_image with memory constraints
CachedNetworkImage(
  imageUrl: lesson.thumbnailUrl,
  memCacheWidth: 400, // Limit cached image width
  memCacheHeight: 300,
  maxWidthDiskCache: 800,
  maxHeightDiskCache: 600,
  cacheManager: CacheManager(
    Config(
      'customCacheKey',
      stalePeriod: Duration(days: 7),
      maxNrOfCacheObjects: 200, // Limit cache size
    ),
  ),
)
```

### Dispose Resources Properly

```dart
class LessonDetailPage extends StatefulWidget {
  @override
  _LessonDetailPageState createState() => _LessonDetailPageState();
}

class _LessonDetailPageState extends State<LessonDetailPage> {
  late VideoPlayerController _videoController;
  late StreamSubscription _attentionSubscription;
  Timer? _timer;
  
  @override
  void dispose() {
    // Critical: Always dispose controllers
    _videoController.dispose();
    _attentionSubscription.cancel();
    _timer?.cancel();
    
    super.dispose();
  }
}
```

### Limit Concurrent Operations

```dart
// Use a pool to limit concurrent lesson downloads
class LessonDownloadManager {
  static const int maxConcurrentDownloads = 3;
  final Queue<String> _downloadQueue = Queue();
  int _activeDownloads = 0;
  
  Future<void> downloadLesson(String lessonId) async {
    if (_activeDownloads >= maxConcurrentDownloads) {
      _downloadQueue.add(lessonId);
      return;
    }
    
    _activeDownloads++;
    try {
      await _performDownload(lessonId);
    } finally {
      _activeDownloads--;
      _processQueue();
    }
  }
  
  void _processQueue() {
    if (_downloadQueue.isNotEmpty && _activeDownloads < maxConcurrentDownloads) {
      final lessonId = _downloadQueue.removeFirst();
      downloadLesson(lessonId);
    }
  }
}
```

### Stream Management

```dart
// Use broadcast streams carefully and dispose
class AttentionMonitoringService {
  StreamController<AttentionData>? _controller;
  
  Stream<AttentionData> get attentionStream {
    _controller ??= StreamController<AttentionData>.broadcast(
      onCancel: _onStreamCancel,
    );
    return _controller!.stream;
  }
  
  void _onStreamCancel() {
    // Clean up when no one is listening
    if (!_controller!.hasListener) {
      _stopCameraProcessing();
      _controller?.close();
      _controller = null;
    }
  }
}
```

---

## 4. Network Optimization

### API Request Batching

```dart
class LessonRepository {
  // Batch multiple lesson requests
  Future<List<Lesson>> fetchLessonsBatch(List<String> lessonIds) async {
    // Instead of N separate API calls, make 1 call
    final response = await _apiClient.post('/lessons/batch', {
      'lesson_ids': lessonIds,
    });
    return (response.data as List)
        .map((json) => Lesson.fromJson(json))
        .toList();
  }
}
```

### Response Caching

```dart
// Use dio_cache_interceptor for HTTP caching
final dio = Dio()
  ..interceptors.add(
    DioCacheInterceptor(
      options: CacheOptions(
        store: MemCacheStore(),
        policy: CachePolicy.forceCache,
        maxStale: Duration(days: 7),
        priority: CachePriority.high,
      ),
    ),
  );
```

### Compress Request/Response

```dart
// Enable gzip compression
final dio = Dio()
  ..options.headers['Accept-Encoding'] = 'gzip, deflate'
  ..options.responseType = ResponseType.json;

// For large uploads, compress before sending
import 'package:archive/archive.dart';

Future<void> uploadProgressReport(ProgressReport report) async {
  final jsonData = jsonEncode(report.toJson());
  final compressedData = GZipEncoder().encode(utf8.encode(jsonData));
  
  await _apiClient.post(
    '/progress/upload',
    data: compressedData,
    options: Options(
      headers: {'Content-Encoding': 'gzip'},
    ),
  );
}
```

### Optimize Firebase Usage

```dart
// Batch Firestore writes
Future<void> saveMultipleLessons(List<Lesson> lessons) async {
  final batch = FirebaseFirestore.instance.batch();
  
  for (final lesson in lessons) {
    final docRef = FirebaseFirestore.instance
        .collection('lessons')
        .doc(lesson.id);
    batch.set(docRef, lesson.toJson());
  }
  
  await batch.commit(); // Single network round-trip
}

// Use offline persistence
FirebaseFirestore.instance.settings = Settings(
  persistenceEnabled: true,
  cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
);
```

---

## 5. Rendering Performance

### Const Widgets

```dart
// Use const constructors wherever possible
class LessonCard extends StatelessWidget {
  const LessonCard({Key? key, required this.lesson}) : super(key: key);
  
  final Lesson lesson;
  
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          // Const widgets are not rebuilt
          const Icon(Icons.play_arrow),
          const SizedBox(height: 8),
          Text(lesson.title),
        ],
      ),
    );
  }
}
```

### Avoid Expensive Builds

```dart
// Bad: Creates new list every build
Widget build(BuildContext context) {
  return ListView(
    children: lessons.map((lesson) => LessonCard(lesson: lesson)).toList(),
  );
}

// Good: Use ListView.builder for long lists
Widget build(BuildContext context) {
  return ListView.builder(
    itemCount: lessons.length,
    itemBuilder: (context, index) => LessonCard(lesson: lessons[index]),
  );
}
```

### Use RepaintBoundary

```dart
// Isolate expensive widgets to prevent unnecessary repaints
RepaintBoundary(
  child: AttentionMonitoringWidget(), // Heavy camera/ML widget
)
```

### Optimize Animations

```dart
// Use AnimatedBuilder to limit rebuilds
class FadeInAnimation extends StatelessWidget {
  const FadeInAnimation({Key? key, required this.child}) : super(key: key);
  
  final Widget child;
  
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) => Opacity(
        opacity: _animationController.value,
        child: child, // Child not rebuilt
      ),
      child: child, // Passed to builder
    );
  }
}
```

---

## 6. Database Optimization

### Hive Optimization

```dart
// Use lazy box for large datasets
final lazyLessonsBox = await Hive.openLazyBox('lessons');

// Only load data when needed
Future<Lesson?> getLesson(String id) async {
  return await lazyLessonsBox.get(id);
}

// Batch operations
Future<void> saveLessons(List<Lesson> lessons) async {
  await lazyLessonsBox.putAll(
    Map.fromEntries(
      lessons.map((lesson) => MapEntry(lesson.id, lesson)),
    ),
  );
}

// Compact database regularly
await lazyLessonsBox.compact();
```

### Query Optimization

```dart
// Bad: Load all then filter
final allLessons = lessonsBox.values.toList();
final mathLessons = allLessons.where((l) => l.subject == 'math').toList();

// Good: Filter during retrieval
final mathLessons = lessonsBox.values
    .where((l) => l.subject == 'math')
    .toList();

// Better: Use indexes
final mathLessonsBox = Hive.box('math_lessons'); // Separate box per subject
```

---

## 7. Build Configuration Optimizations

### Flutter Build Flags

```bash
# Production build with all optimizations
flutter build apk --release \
  --obfuscate \
  --split-debug-info=./build/symbols \
  --split-per-abi \
  --tree-shake-icons \
  --no-pub \
  --target-platform android-arm64

# Additional dart2js flags for web
flutter build web --release \
  --web-renderer canvaskit \
  --dart-define=dart.vm.product=true \
  --no-source-maps
```

### Analyze Bundle Size

```bash
# Analyze APK
flutter build apk --analyze-size --target-platform android-arm64

# Generates size analysis at:
# build/apk-code-size-analysis_01.json

# Visualize with DevTools
dart devtools --appSizeBase=build/apk-code-size-analysis_01.json
```

---

## 8. Profiling Tools

### Flutter DevTools

```bash
# Run app in profile mode
flutter run --profile

# Launch DevTools
flutter pub global activate devtools
flutter pub global run devtools

# Or use Android Studio/VS Code extension
```

**Key Metrics to Monitor:**
- Frame rendering time (should be < 16.67ms for 60 FPS)
- Memory usage and leaks
- Network requests duration
- CPU usage

### Performance Overlay

```dart
void main() {
  runApp(
    MaterialApp(
      showPerformanceOverlay: true, // Shows FPS and frame times
      home: HomePage(),
    ),
  );
}
```

### Custom Performance Metrics

```dart
import 'package:firebase_performance/firebase_performance.dart';

class LessonLoadMetrics {
  static Future<T> trackLessonLoad<T>(
    String lessonId,
    Future<T> Function() operation,
  ) async {
    final trace = FirebasePerformance.instance.newTrace('lesson_load');
    trace.putAttribute('lesson_id', lessonId);
    
    await trace.start();
    
    try {
      final result = await operation();
      trace.setMetric('success', 1);
      return result;
    } catch (e) {
      trace.setMetric('success', 0);
      rethrow;
    } finally {
      await trace.stop();
    }
  }
}

// Usage
final lesson = await LessonLoadMetrics.trackLessonLoad(
  lessonId,
  () => lessonRepository.fetchLesson(lessonId),
);
```

---

## 9. Performance Testing

### Create Performance Tests

```dart
// test/performance/app_startup_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  
  testWidgets('App startup performance', (tester) async {
    // Measure startup time
    final stopwatch = Stopwatch()..start();
    
    await tester.pumpWidget(MyApp());
    await tester.pumpAndSettle();
    
    stopwatch.stop();
    
    // Should start in < 2 seconds
    expect(stopwatch.elapsedMilliseconds, lessThan(2000));
    
    // Report performance
    await binding.reportData();
  });
  
  testWidgets('Lesson list scroll performance', (tester) async {
    await tester.pumpWidget(MyApp());
    await tester.pumpAndSettle();
    
    // Navigate to lesson library
    await tester.tap(find.text('Lessons'));
    await tester.pumpAndSettle();
    
    // Measure scroll performance
    await binding.watchPerformance(() async {
      await tester.fling(
        find.byType(ListView),
        Offset(0, -500),
        5000,
      );
      await tester.pumpAndSettle();
    });
    
    // Check frame times
    final summary = binding.framePolicy.summary;
    expect(summary.percentile90, lessThan(Duration(milliseconds: 20)));
  });
}
```

### Run Performance Tests

```bash
# Run performance tests
flutter test test/performance/

# Integration performance tests
flutter test integration_test/performance_test.dart \
  --profile \
  --dart-define=flutter.profile.timeline=true

# Analyze results
flutter run --profile --trace-startup --cache-startup-profile
```

---

## 10. Monitoring in Production

### Set Performance Budgets

```dart
// Set performance monitoring thresholds
FirebasePerformance.instance.setPerformanceCollectionEnabled(true);

// Custom traces with targets
final trace = FirebasePerformance.instance.newTrace('lesson_load');
trace.putAttribute('target_ms', '2000'); // Target: 2 seconds
```

### Key Metrics Dashboard

Monitor these metrics in Firebase Console:
- App start time (target: < 2s)
- Screen rendering (target: < 500ms)
- Network request duration (target: < 2s)
- Screen frozen frames (target: < 0.1%)
- Slow rendering frames (target: < 1%)

### Automated Performance Testing in CI

```yaml
# .github/workflows/performance-test.yml
name: Performance Tests

on: [pull_request]

jobs:
  performance:
    runs-on: macos-latest
    
    steps:
      - uses: actions/checkout@v4
      
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.24.0'
      
      - name: Run performance tests
        run: |
          flutter test test/performance/ --coverage
      
      - name: Check performance budgets
        run: |
          # Fail if startup time > 2s or frame time > 16ms
          dart scripts/check_performance_budgets.dart
```

---

## Performance Checklist

Before each release:

### App Size
- [ ] Android APK < 50 MB (per ABI)
- [ ] iOS IPA < 100 MB
- [ ] Web bundle < 2 MB (initial load)
- [ ] Unused resources removed
- [ ] Images optimized (WebP/compressed)

### Startup Time
- [ ] Cold start < 2 seconds
- [ ] Warm start < 1 second
- [ ] Non-critical services deferred
- [ ] Firebase initialized efficiently

### Memory
- [ ] Peak usage < 150 MB
- [ ] No memory leaks detected
- [ ] Images cached with limits
- [ ] Controllers disposed properly

### Rendering
- [ ] Consistent 60 FPS
- [ ] Const widgets used
- [ ] ListView.builder for long lists
- [ ] RepaintBoundary for heavy widgets

### Network
- [ ] API responses < 2 seconds
- [ ] Requests batched where possible
- [ ] Responses cached
- [ ] Compression enabled

### Database
- [ ] Queries optimized
- [ ] Lazy loading for large datasets
- [ ] Indexes used appropriately
- [ ] Regular compaction scheduled

---

## Tools & Resources

### Profiling Tools
- Flutter DevTools
- Android Studio Profiler
- Xcode Instruments
- Firebase Performance Monitoring

### Analysis Tools
- `flutter analyze`
- `flutter build --analyze-size`
- Chrome DevTools (for web)

### Testing Tools
- Integration tests
- Performance tests
- Memory leak detection
- Network throttling

---

## Next Steps

After optimizing performance:
1. Run full performance test suite
2. Test on low-end devices
3. Monitor metrics in production
4. Set up alerts for regressions
5. Regular performance audits (monthly)

Refer to [Security Hardening Guide](security_hardening_guide.md) next.
