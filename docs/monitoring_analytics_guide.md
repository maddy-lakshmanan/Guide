# Monitoring & Analytics Setup Guide

## Overview

Comprehensive monitoring and analytics strategy for the Guided app to track performance, user behavior, crashes, and business metrics.

**Monitoring Stack:**
- Firebase Crashlytics: Crash reporting
- Firebase Analytics: User behavior and events
- Firebase Performance Monitoring: App performance metrics
- Google Analytics 4: Web analytics
- Custom dashboards: Business metrics

---

## 1. Firebase Crashlytics Setup

### Initialize Crashlytics

```dart
// lib/main.dart
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Enable Crashlytics only in staging/production
  final config = EnvironmentConfig.current;
  if (config.enableCrashlytics) {
    await _initializeCrashlytics();
  }
  
  runApp(MyApp());
}

Future<void> _initializeCrashlytics() async {
  // Pass all uncaught errors to Crashlytics
  FlutterError.onError = (errorDetails) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  };
  
  // Pass all uncaught asynchronous errors to Crashlytics
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };
  
  // Set user identifier
  await FirebaseCrashlytics.instance.setUserIdentifier('user_id');
  
  // Set custom keys for context
  await FirebaseCrashlytics.instance.setCustomKey('environment', 
      EnvironmentConfig.current.environmentName);
}
```

### Custom Crash Reporting

```dart
// lib/core/monitoring/crash_reporter.dart
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

class CrashReporter {
  static final _crashlytics = FirebaseCrashlytics.instance;
  
  // Log custom errors
  static Future<void> logError(
    dynamic exception,
    StackTrace? stackTrace, {
    String? reason,
    bool fatal = false,
    Map<String, dynamic>? additionalInfo,
  }) async {
    // Set custom keys for context
    if (additionalInfo != null) {
      for (final entry in additionalInfo.entries) {
        await _crashlytics.setCustomKey(entry.key, entry.value.toString());
      }
    }
    
    // Record error
    await _crashlytics.recordError(
      exception,
      stackTrace,
      reason: reason,
      fatal: fatal,
    );
  }
  
  // Set user context
  static Future<void> setUserContext({
    required String userId,
    required String userRole,
    String? grade,
    String? subscriptionTier,
  }) async {
    await _crashlytics.setUserIdentifier(userId);
    await _crashlytics.setCustomKey('user_role', userRole);
    if (grade != null) {
      await _crashlytics.setCustomKey('grade', grade);
    }
    if (subscriptionTier != null) {
      await _crashlytics.setCustomKey('subscription', subscriptionTier);
    }
  }
  
  // Log breadcrumb
  static Future<void> logBreadcrumb(String message) async {
    await _crashlytics.log(message);
  }
  
  // Test crash reporting (debug only)
  static Future<void> testCrash() async {
    if (kDebugMode) {
      await _crashlytics.recordError(
        Exception('Test crash'),
        StackTrace.current,
        reason: 'Testing Crashlytics integration',
      );
    }
  }
}

// Usage throughout app
try {
  await lessonRepository.fetchLesson(lessonId);
} catch (e, stackTrace) {
  await CrashReporter.logError(
    e,
    stackTrace,
    reason: 'Failed to fetch lesson',
    additionalInfo: {
      'lesson_id': lessonId,
      'user_id': currentUser.id,
      'retry_count': retryCount,
    },
  );
  
  // Show user-friendly error
  showErrorDialog('Unable to load lesson. Please try again.');
}
```

### Crash-Free User Tracking

```dart
// Track crash-free sessions
class SessionTracker {
  static DateTime? _sessionStart;
  
  static void startSession() {
    _sessionStart = DateTime.now();
    CrashReporter.logBreadcrumb('Session started');
  }
  
  static void endSession() {
    if (_sessionStart != null) {
      final duration = DateTime.now().difference(_sessionStart!);
      CrashReporter.logBreadcrumb(
        'Session ended after ${duration.inMinutes} minutes'
      );
      _sessionStart = null;
    }
  }
}
```

---

## 2. Firebase Analytics Setup

### Initialize Analytics

```dart
// lib/core/analytics/analytics_service.dart
import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  static final FirebaseAnalyticsObserver observer =
      FirebaseAnalyticsObserver(analytics: _analytics);
  
  // Enable/disable based on user consent
  static Future<void> setEnabled(bool enabled) async {
    await _analytics.setAnalyticsCollectionEnabled(enabled);
  }
  
  // Set user properties
  static Future<void> setUserProperties({
    required String userId,
    required String role,
    String? ageGroup,
    String? gradeLevel,
    String? subscriptionTier,
  }) async {
    await _analytics.setUserId(id: userId);
    await _analytics.setUserProperty(name: 'user_role', value: role);
    
    if (ageGroup != null) {
      await _analytics.setUserProperty(name: 'age_group', value: ageGroup);
    }
    if (gradeLevel != null) {
      await _analytics.setUserProperty(name: 'grade_level', value: gradeLevel);
    }
    if (subscriptionTier != null) {
      await _analytics.setUserProperty(
        name: 'subscription_tier',
        value: subscriptionTier,
      );
    }
  }
  
  // Screen view tracking
  static Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    await _analytics.logScreenView(
      screenName: screenName,
      screenClass: screenClass ?? screenName,
    );
  }
}
```

### Custom Events

```dart
// lib/core/analytics/analytics_events.dart
class AnalyticsEvents {
  // Learning events
  static Future<void> logLessonStarted({
    required String lessonId,
    required String subject,
    required String difficulty,
  }) async {
    await AnalyticsService._analytics.logEvent(
      name: 'lesson_started',
      parameters: {
        'lesson_id': lessonId,
        'subject': subject,
        'difficulty': difficulty,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }
  
  static Future<void> logLessonCompleted({
    required String lessonId,
    required Duration duration,
    required double score,
    required double attentionAverage,
  }) async {
    await AnalyticsService._analytics.logEvent(
      name: 'lesson_completed',
      parameters: {
        'lesson_id': lessonId,
        'duration_seconds': duration.inSeconds,
        'score': score,
        'attention_avg': attentionAverage,
        'success': score >= 70,
      },
    );
  }
  
  // Attention monitoring events
  static Future<void> logAttentionAlert({
    required String lessonId,
    required double attentionScore,
  }) async {
    await AnalyticsService._analytics.logEvent(
      name: 'attention_alert',
      parameters: {
        'lesson_id': lessonId,
        'attention_score': attentionScore,
      },
    );
  }
  
  // Gamification events
  static Future<void> logAchievementEarned({
    required String achievementId,
    required String achievementType,
    required int xpEarned,
  }) async {
    await AnalyticsService._analytics.logEvent(
      name: 'achievement_earned',
      parameters: {
        'achievement_id': achievementId,
        'achievement_type': achievementType,
        'xp_earned': xpEarned,
      },
    );
  }
  
  static Future<void> logLevelUp({
    required int newLevel,
    required int totalXP,
  }) async {
    await AnalyticsService._analytics.logEvent(
      name: 'level_up',
      parameters: {
        'new_level': newLevel,
        'total_xp': totalXP,
      },
    );
  }
  
  // E-commerce events (subscriptions)
  static Future<void> logPurchase({
    required String transactionId,
    required String productId,
    required double price,
    required String currency,
  }) async {
    await AnalyticsService._analytics.logPurchase(
      transactionId: transactionId,
      value: price,
      currency: currency,
      parameters: {
        'product_id': productId,
      },
    );
  }
  
  static Future<void> logBeginCheckout({
    required String productId,
    required double price,
  }) async {
    await AnalyticsService._analytics.logBeginCheckout(
      value: price,
      currency: 'USD',
      items: [
        AnalyticsEventItem(
          itemId: productId,
          itemName: _getProductName(productId),
          itemCategory: 'subscription',
          price: price,
        ),
      ],
    );
  }
  
  // User engagement
  static Future<void> logSearch({
    required String searchTerm,
    required String searchContext,
  }) async {
    await AnalyticsService._analytics.logSearch(
      searchTerm: searchTerm,
      parameters: {
        'search_context': searchContext,
      },
    );
  }
  
  static Future<void> logShare({
    required String contentType,
    required String contentId,
    required String method,
  }) async {
    await AnalyticsService._analytics.logShare(
      contentType: contentType,
      itemId: contentId,
      method: method,
    );
  }
  
  // Parent/Teacher engagement
  static Future<void> logParentDashboardView({
    required String childId,
  }) async {
    await AnalyticsService._analytics.logEvent(
      name: 'parent_dashboard_view',
      parameters: {
        'child_id': childId,
      },
    );
  }
  
  static Future<void> logTeacherAssignmentCreated({
    required String assignmentId,
    required int studentCount,
    required String dueDate,
  }) async {
    await AnalyticsService._analytics.logEvent(
      name: 'teacher_assignment_created',
      parameters: {
        'assignment_id': assignmentId,
        'student_count': studentCount,
        'due_date': dueDate,
      },
    );
  }
  
  static String _getProductName(String productId) {
    // Map product ID to name
    final products = {
      'monthly_premium': 'Guided Premium Monthly',
      'yearly_premium': 'Guided Premium Yearly',
      'family_plan': 'Guided Family Plan',
    };
    return products[productId] ?? 'Unknown Product';
  }
}
```

### User Flow Tracking

```dart
// Track funnel conversions
class FunnelTracker {
  static Future<void> trackOnboardingFunnel(String step) async {
    await AnalyticsService._analytics.logEvent(
      name: 'onboarding_step',
      parameters: {
        'step': step,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }
  
  static Future<void> trackSubscriptionFunnel(String step) async {
    await AnalyticsService._analytics.logEvent(
      name: 'subscription_funnel',
      parameters: {
        'step': step,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }
}
```

---

## 3. Firebase Performance Monitoring

### Initialize Performance Monitoring

```dart
// lib/core/monitoring/performance_service.dart
import 'package:firebase_performance/firebase_performance.dart';

class PerformanceService {
  static final FirebasePerformance _performance = FirebasePerformance.instance;
  
  // Enable/disable performance monitoring
  static Future<void> setEnabled(bool enabled) async {
    await _performance.setPerformanceCollectionEnabled(enabled);
  }
  
  // Create custom trace
  static Trace startTrace(String name) {
    return _performance.newTrace(name);
  }
  
  // HTTP metric (automatic with http_interceptor)
  static HttpMetric startHttpMetric(String url, HttpMethod method) {
    return _performance.newHttpMetric(url, method);
  }
}

// Custom traces for key operations
class PerformanceTraces {
  // App startup
  static Future<void> trackAppStartup(Future<void> Function() startup) async {
    final trace = PerformanceService.startTrace('app_startup');
    await trace.start();
    
    try {
      await startup();
      await trace.setMetric('success', 1);
    } catch (e) {
      await trace.setMetric('success', 0);
      rethrow;
    } finally {
      await trace.stop();
    }
  }
  
  // Lesson loading
  static Future<T> trackLessonLoad<T>(
    String lessonId,
    Future<T> Function() operation,
  ) async {
    final trace = PerformanceService.startTrace('lesson_load');
    trace.putAttribute('lesson_id', lessonId);
    await trace.start();
    
    try {
      final result = await operation();
      await trace.setMetric('success', 1);
      return result;
    } catch (e) {
      await trace.setMetric('success', 0);
      rethrow;
    } finally {
      await trace.stop();
    }
  }
  
  // Video processing
  static Future<void> trackVideoProcessing(
    Future<void> Function() operation,
  ) async {
    final trace = PerformanceService.startTrace('video_processing');
    await trace.start();
    
    try {
      await operation();
    } finally {
      await trace.stop();
    }
  }
  
  // Database operations
  static Future<T> trackDatabaseQuery<T>(
    String queryName,
    Future<T> Function() query,
  ) async {
    final trace = PerformanceService.startTrace('database_$queryName');
    await trace.start();
    
    try {
      return await query();
    } finally {
      await trace.stop();
    }
  }
}
```

### HTTP Metrics Interceptor

```dart
// lib/core/network/performance_interceptor.dart
import 'package:dio/dio.dart';
import 'package:firebase_performance/firebase_performance.dart';

class PerformanceInterceptor extends Interceptor {
  final Map<RequestOptions, HttpMetric> _metrics = {};
  
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Start HTTP metric
    final metric = FirebasePerformance.instance.newHttpMetric(
      options.uri.toString(),
      _getHttpMethod(options.method),
    );
    
    await metric.start();
    _metrics[options] = metric;
    
    handler.next(options);
  }
  
  @override
  void onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    final metric = _metrics[response.requestOptions];
    
    if (metric != null) {
      metric
        ..responseStatusCode = response.statusCode
        ..responsePayloadSize = response.data.toString().length;
      
      await metric.stop();
      _metrics.remove(response.requestOptions);
    }
    
    handler.next(response);
  }
  
  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final metric = _metrics[err.requestOptions];
    
    if (metric != null) {
      metric.responseStatusCode = err.response?.statusCode ?? 0;
      await metric.stop();
      _metrics.remove(err.requestOptions);
    }
    
    handler.next(err);
  }
  
  HttpMethod _getHttpMethod(String method) {
    switch (method.toUpperCase()) {
      case 'GET':
        return HttpMethod.Get;
      case 'POST':
        return HttpMethod.Post;
      case 'PUT':
        return HttpMethod.Put;
      case 'DELETE':
        return HttpMethod.Delete;
      case 'PATCH':
        return HttpMethod.Patch;
      default:
        return HttpMethod.Get;
    }
  }
}
```

### Screen Rendering Metrics

```dart
// Track screen rendering performance
class ScreenPerformanceTracker extends StatefulWidget {
  final Widget child;
  final String screenName;
  
  const ScreenPerformanceTracker({
    Key? key,
    required this.child,
    required this.screenName,
  }) : super(key: key);
  
  @override
  State<ScreenPerformanceTracker> createState() =>
      _ScreenPerformanceTrackerState();
}

class _ScreenPerformanceTrackerState extends State<ScreenPerformanceTracker> {
  Trace? _trace;
  
  @override
  void initState() {
    super.initState();
    _startTrace();
  }
  
  void _startTrace() async {
    _trace = FirebasePerformance.instance.newTrace(
      'screen_${widget.screenName}',
    );
    await _trace?.start();
    
    // Stop trace after screen is fully rendered
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _trace?.stop();
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

// Usage
class LessonDetailPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ScreenPerformanceTracker(
      screenName: 'lesson_detail',
      child: Scaffold(
        // ... page content
      ),
    );
  }
}
```

---

## 4. Custom Dashboards

### Firebase Console Configuration

1. **Crashlytics Dashboard:**
   - Set crash-free users target: 99.5%
   - Configure alerts for crash spikes
   - Track top crashes by count
   - Monitor crashes by OS version

2. **Analytics Dashboard:**
   - Daily/Monthly Active Users (DAU/MAU)
   - User retention (1-day, 7-day, 30-day)
   - Conversion funnels (onboarding, subscription)
   - Event analytics (lesson completions, achievements)

3. **Performance Dashboard:**
   - App startup time (target: < 2s)
   - Screen rendering (target: < 500ms)
   - API request duration (target: < 2s)
   - Network success rate (target: > 99%)

### BigQuery Export Setup

```sql
-- Enable BigQuery export in Firebase Console
-- Then query data with SQL

-- Daily active users by grade level
SELECT
  user_properties.value.string_value AS grade_level,
  COUNT(DISTINCT user_pseudo_id) AS daily_active_users
FROM
  `project.analytics_dataset.events_*`
WHERE
  _TABLE_SUFFIX = FORMAT_DATE('%Y%m%d', CURRENT_DATE())
  AND event_name = 'user_engagement'
GROUP BY
  grade_level;

-- Lesson completion rate by subject
SELECT
  event_params.value.string_value AS subject,
  COUNT(DISTINCT CASE WHEN event_name = 'lesson_started' THEN user_pseudo_id END) AS started,
  COUNT(DISTINCT CASE WHEN event_name = 'lesson_completed' THEN user_pseudo_id END) AS completed,
  ROUND(COUNT(DISTINCT CASE WHEN event_name = 'lesson_completed' THEN user_pseudo_id END) * 100.0 / 
        COUNT(DISTINCT CASE WHEN event_name = 'lesson_started' THEN user_pseudo_id END), 2) AS completion_rate
FROM
  `project.analytics_dataset.events_*`
WHERE
  _TABLE_SUFFIX BETWEEN FORMAT_DATE('%Y%m%d', DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY)) 
                    AND FORMAT_DATE('%Y%m%d', CURRENT_DATE())
  AND event_name IN ('lesson_started', 'lesson_completed')
GROUP BY
  subject;

-- Average attention score over time
SELECT
  DATE(TIMESTAMP_MICROS(event_timestamp)) AS date,
  AVG(event_params.value.double_value) AS avg_attention_score
FROM
  `project.analytics_dataset.events_*`,
  UNNEST(event_params) AS event_params
WHERE
  _TABLE_SUFFIX BETWEEN FORMAT_DATE('%Y%m%d', DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY))
                    AND FORMAT_DATE('%Y%m%d', CURRENT_DATE())
  AND event_name = 'lesson_completed'
  AND event_params.key = 'attention_avg'
GROUP BY
  date
ORDER BY
  date;
```

---

## 5. Alerting Configuration

### Firebase Console Alerts

```javascript
// Set up alerts in Firebase Console:

// 1. Crash Alerts
{
  "name": "High Crash Rate",
  "condition": "crash_free_rate < 99.0",
  "channels": ["email", "slack"],
  "recipients": ["team@guided.app"]
}

// 2. Performance Alerts
{
  "name": "Slow App Startup",
  "condition": "app_startup > 3000ms",
  "channels": ["email"],
  "recipients": ["performance-team@guided.app"]
}

// 3. API Error Rate
{
  "name": "API Errors Spike",
  "condition": "http_error_rate > 5%",
  "channels": ["slack", "pagerduty"],
  "recipients": ["backend-team@guided.app"]
}
```

### Custom Alert Service

```dart
// lib/core/monitoring/alert_service.dart
class AlertService {
  static Future<void> sendCustomAlert({
    required String title,
    required String message,
    required AlertSeverity severity,
  }) async {
    // Send to Slack
    await _sendSlackNotification(title, message, severity);
    
    // Log to Crashlytics
    await FirebaseCrashlytics.instance.log(
      'Alert: $title - $message (Severity: $severity)'
    );
    
    // Send push notification to admins (if critical)
    if (severity == AlertSeverity.critical) {
      await _sendAdminPushNotification(title, message);
    }
  }
  
  static Future<void> _sendSlackNotification(
    String title,
    String message,
    AlertSeverity severity,
  ) async {
    final webhookUrl = 'YOUR_SLACK_WEBHOOK_URL';
    final color = severity == AlertSeverity.critical ? 'danger' : 'warning';
    
    await http.post(
      Uri.parse(webhookUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'attachments': [
          {
            'color': color,
            'title': title,
            'text': message,
            'footer': 'Guided Monitoring',
            'ts': DateTime.now().millisecondsSinceEpoch ~/ 1000,
          }
        ]
      }),
    );
  }
}

enum AlertSeverity { info, warning, error, critical }
```

---

## 6. Monitoring Checklist

### Setup
- [ ] Firebase Crashlytics initialized
- [ ] Firebase Analytics enabled
- [ ] Performance Monitoring configured
- [ ] Custom events implemented
- [ ] User properties set
- [ ] HTTP metrics tracking

### Dashboards
- [ ] Crashlytics dashboard configured
- [ ] Analytics reports created
- [ ] Performance targets set
- [ ] BigQuery export enabled
- [ ] Custom queries written

### Alerts
- [ ] Crash rate alerts configured
- [ ] Performance alerts set up
- [ ] Error rate monitoring enabled
- [ ] Slack notifications working
- [ ] Email alerts tested

### Compliance
- [ ] Analytics consent obtained
- [ ] COPPA compliance verified
- [ ] Data retention configured
- [ ] Privacy policy updated

---

## Next Steps

After setting up monitoring:
1. Monitor metrics for 1 week
2. Adjust alert thresholds
3. Create custom reports
4. Train team on dashboards
5. Regular review meetings (weekly)

Refer to [Beta Testing Guide](beta_testing_guide.md) next.
