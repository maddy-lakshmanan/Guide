import 'package:firebase_performance/firebase_performance.dart';

/// Service for Firebase Performance Monitoring operations
class PerformanceMonitoringService {
  final FirebasePerformance _performance;

  PerformanceMonitoringService({FirebasePerformance? performance})
      : _performance = performance ?? FirebasePerformance.instance;

  /// Initialize Performance Monitoring
  Future<void> initialize() async {
    await _performance.setPerformanceCollectionEnabled(true);
  }

  // ==================== TRACES ====================

  /// Start a custom trace
  Future<Trace> startTrace(String traceName) async {
    final trace = _performance.newTrace(traceName);
    await trace.start();
    return trace;
  }

  /// Stop a trace
  Future<void> stopTrace(Trace trace) async {
    await trace.stop();
  }

  /// Run a traced operation
  Future<T> runTraced<T>(
    String traceName,
    Future<T> Function() operation, {
    Map<String, String>? attributes,
    Map<String, int>? metrics,
  }) async {
    final trace = await startTrace(traceName);

    // Set attributes if provided
    if (attributes != null) {
      for (final entry in attributes.entries) {
        trace.putAttribute(entry.key, entry.value);
      }
    }

    // Set initial metrics if provided
    if (metrics != null) {
      for (final entry in metrics.entries) {
        trace.setMetric(entry.key, entry.value);
      }
    }

    try {
      final result = await operation();
      await stopTrace(trace);
      return result;
    } catch (e) {
      trace.putAttribute('error', e.toString());
      await stopTrace(trace);
      rethrow;
    }
  }

  // ==================== COMMON TRACES ====================

  /// Trace app startup
  Future<void> traceAppStartup(Future<void> Function() startup) async {
    await runTraced('app_startup', startup);
  }

  /// Trace login
  Future<T> traceLogin<T>(Future<T> Function() loginOperation) async {
    return runTraced('login', loginOperation);
  }

  /// Trace lesson load
  Future<T> traceLesson<T>(
    String lessonId,
    Future<T> Function() lessonOperation,
  ) async {
    return runTraced(
      'lesson_load',
      lessonOperation,
      attributes: {'lesson_id': lessonId},
    );
  }

  /// Trace content download
  Future<T> traceContentDownload<T>(
    String contentType,
    int sizeBytes,
    Future<T> Function() downloadOperation,
  ) async {
    return runTraced(
      'content_download',
      downloadOperation,
      attributes: {'content_type': contentType},
      metrics: {'size_bytes': sizeBytes},
    );
  }

  /// Trace database operation
  Future<T> traceDatabaseOperation<T>(
    String operationType,
    Future<T> Function() dbOperation,
  ) async {
    return runTraced(
      'db_operation',
      dbOperation,
      attributes: {'operation': operationType},
    );
  }

  /// Trace API call
  Future<T> traceApiCall<T>(
    String endpoint,
    Future<T> Function() apiCall,
  ) async {
    return runTraced(
      'api_call',
      apiCall,
      attributes: {'endpoint': endpoint},
    );
  }

  /// Trace sync operation
  Future<T> traceSyncOperation<T>(
    String syncType,
    Future<T> Function() syncOperation,
  ) async {
    return runTraced(
      'sync_operation',
      syncOperation,
      attributes: {'sync_type': syncType},
    );
  }

  /// Trace attention monitoring
  Future<T> traceAttentionMonitoring<T>(
    Future<T> Function() monitoringOperation,
  ) async {
    return runTraced('attention_monitoring', monitoringOperation);
  }

  /// Trace video playback
  Future<T> traceVideoPlayback<T>(
    String videoId,
    Future<T> Function() playbackOperation,
  ) async {
    return runTraced(
      'video_playback',
      playbackOperation,
      attributes: {'video_id': videoId},
    );
  }

  // ==================== TRACE ATTRIBUTES ====================

  /// Add attribute to active trace
  void addTraceAttribute(Trace trace, String key, String value) {
    trace.putAttribute(key, value);
  }

  /// Add multiple attributes to active trace
  void addTraceAttributes(Trace trace, Map<String, String> attributes) {
    for (final entry in attributes.entries) {
      trace.putAttribute(entry.key, entry.value);
    }
  }

  /// Remove attribute from active trace
  void removeTraceAttribute(Trace trace, String key) {
    trace.removeAttribute(key);
  }

  // ==================== TRACE METRICS ====================

  /// Set metric value
  void setTraceMetric(Trace trace, String metricName, int value) {
    trace.setMetric(metricName, value);
  }

  /// Increment metric
  void incrementTraceMetric(Trace trace, String metricName, int increment) {
    trace.incrementMetric(metricName, increment);
  }

  /// Get metric value
  int getTraceMetric(Trace trace, String metricName) {
    return trace.getMetric(metricName);
  }

  // ==================== HTTP METRIC ====================

  /// Create HTTP metric
  HttpMetric createHttpMetric(String url, HttpMethod httpMethod) {
    return _performance.newHttpMetric(url, httpMethod);
  }

  /// Run HTTP request with metric tracking
  Future<T> runHttpMetric<T>(
    String url,
    HttpMethod method,
    Future<T> Function(HttpMetric metric) request, {
    int? responseCode,
    int? requestPayloadSize,
    int? responsePayloadSize,
    String? responseContentType,
  }) async {
    final metric = createHttpMetric(url, method);
    await metric.start();

    try {
      final result = await request(metric);

      // Set HTTP response attributes
      if (responseCode != null) {
        metric.httpResponseCode = responseCode;
      }
      if (requestPayloadSize != null) {
        metric.requestPayloadSize = requestPayloadSize;
      }
      if (responsePayloadSize != null) {
        metric.responsePayloadSize = responsePayloadSize;
      }
      if (responseContentType != null) {
        metric.responseContentType = responseContentType;
      }

      await metric.stop();
      return result;
    } catch (e) {
      metric.putAttribute('error', e.toString());
      await metric.stop();
      rethrow;
    }
  }

  // ==================== SCREEN TRACES ====================

  /// Track screen rendering performance
  Future<void> trackScreenRender(
    String screenName,
    Future<void> Function() renderOperation,
  ) async {
    await runTraced(
      'screen_render',
      renderOperation,
      attributes: {'screen_name': screenName},
    );
  }

  // ==================== CUSTOM METRICS ====================

  /// Track custom operation with detailed metrics
  Future<T> trackOperation<T>({
    required String name,
    required Future<T> Function() operation,
    Map<String, String>? attributes,
    Map<String, int>? initialMetrics,
    void Function(Trace trace)? onComplete,
  }) async {
    final trace = await startTrace(name);

    // Set attributes
    if (attributes != null) {
      addTraceAttributes(trace, attributes);
    }

    // Set initial metrics
    if (initialMetrics != null) {
      for (final entry in initialMetrics.entries) {
        setTraceMetric(trace, entry.key, entry.value);
      }
    }

    try {
      final result = await operation();
      
      // Allow caller to add final metrics
      onComplete?.call(trace);
      
      await stopTrace(trace);
      return result;
    } catch (e) {
      trace.putAttribute('error', e.toString());
      await stopTrace(trace);
      rethrow;
    }
  }

  // ==================== PERFORMANCE CONTROL ====================

  /// Check if performance collection is enabled
  Future<bool> isPerformanceCollectionEnabled() async {
    return await _performance.isPerformanceCollectionEnabled();
  }

  /// Enable performance collection
  Future<void> enablePerformanceCollection() async {
    await _performance.setPerformanceCollectionEnabled(true);
  }

  /// Disable performance collection
  Future<void> disablePerformanceCollection() async {
    await _performance.setPerformanceCollectionEnabled(false);
  }

  // ==================== INSTRUMENTATION ====================

  /// Measure widget build performance
  Future<Duration> measureBuildTime(Future<void> Function() build) async {
    final stopwatch = Stopwatch()..start();
    await build();
    stopwatch.stop();
    return stopwatch.elapsed;
  }

  /// Track frame rendering time
  Future<void> trackFrameRenderTime(
    String context,
    Duration renderTime,
  ) async {
    final trace = await startTrace('frame_render');
    trace.putAttribute('context', context);
    trace.setMetric('render_time_ms', renderTime.inMilliseconds);
    await stopTrace(trace);
  }

  /// Track memory usage
  Future<void> trackMemoryUsage(
    String context,
    int memoryBytes,
  ) async {
    final trace = await startTrace('memory_usage');
    trace.putAttribute('context', context);
    trace.setMetric('memory_bytes', memoryBytes);
    await stopTrace(trace);
  }
}
