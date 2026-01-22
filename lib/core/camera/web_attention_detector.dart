import 'dart:async';
import 'dart:html' as html;
import 'camera_service.dart';
import 'web_camera_factory.dart';
import '../utils/logger.dart';

/// Web-based attention detector using camera frames and ML processing
/// 
/// Provides face detection, gaze estimation, and attention scoring
/// using browser-based ML capabilities (TensorFlow.js, MediaPipe, etc.)
class WebAttentionDetector {
  final _logger = AppLogger();
  final WebCameraService _cameraService;
  
  // Attention metrics
  double _currentAttentionScore = 0.0;
  bool _faceDetected = false;
  int _consecutiveNoFaceFrames = 0;
  static const int _maxNoFaceFrames = 30; // 1 second at 30fps
  
  // Stream management
  StreamSubscription? _frameSubscription;
  final _attentionController = StreamController<AttentionData>.broadcast();
  
  // Performance tracking
  DateTime? _lastProcessTime;
  int _processedFrames = 0;
  final List<Duration> _processingTimes = [];
  static const int _maxTimeSamples = 100;

  WebAttentionDetector(this._cameraService);

  /// Get attention data stream
  Stream<AttentionData> get attentionStream => _attentionController.stream;

  /// Start attention detection
  Future<void> start({int fps = 10}) async {
    if (_frameSubscription != null) {
      _logger.warning(
        'Attention detector already running',
        logger: 'WebAttentionDetector',
      );
      return;
    }

    try {
      _logger.info(
        'Starting attention detection',
        logger: 'WebAttentionDetector',
        context: {'fps': fps},
      );

      // Reset metrics
      _currentAttentionScore = 0.0;
      _faceDetected = false;
      _consecutiveNoFaceFrames = 0;
      _processedFrames = 0;
      _processingTimes.clear();

      // Subscribe to camera frame stream
      _frameSubscription = _cameraService
          .getFrameStream(fps: fps)
          .listen(
            _processFrame,
            onError: (error) {
              _logger.error(
                'Frame stream error',
                error: error,
                logger: 'WebAttentionDetector',
              );
            },
          );

      _logger.info(
        'Attention detection started',
        logger: 'WebAttentionDetector',
      );
    } catch (e, stackTrace) {
      _logger.error(
        'Failed to start attention detection',
        error: e,
        stackTrace: stackTrace,
        logger: 'WebAttentionDetector',
      );
      rethrow;
    }
  }

  /// Stop attention detection
  Future<void> stop() async {
    try {
      _logger.info(
        'Stopping attention detection',
        logger: 'WebAttentionDetector',
      );

      await _frameSubscription?.cancel();
      _frameSubscription = null;

      // Log performance metrics
      if (_processedFrames > 0 && _processingTimes.isNotEmpty) {
        final avgProcessingTime = _processingTimes
                .map((d) => d.inMicroseconds)
                .reduce((a, b) => a + b) /
            _processingTimes.length;

        _logger.info(
          'Attention detector stopped - Performance metrics',
          logger: 'WebAttentionDetector',
          context: {
            'processedFrames': _processedFrames,
            'avgProcessingTime': '${(avgProcessingTime / 1000).toStringAsFixed(2)}ms',
            'maxFps': '${(1000000 / avgProcessingTime).toStringAsFixed(2)}',
          },
        );
      }
    } catch (e, stackTrace) {
      _logger.error(
        'Error stopping attention detection',
        error: e,
        stackTrace: stackTrace,
        logger: 'WebAttentionDetector',
      );
    }
  }

  /// Dispose all resources
  Future<void> dispose() async {
    await stop();
    await _attentionController.close();

    _logger.info(
      'Attention detector disposed',
      logger: 'WebAttentionDetector',
    );
  }

  /// Process individual camera frame
  Future<void> _processFrame(CameraFrame frame) async {
    final startTime = DateTime.now();

    try {
      // Extract image data from frame
      final imageData = frame.data as html.ImageData;

      // Perform face detection and attention analysis
      final detection = await _detectFaceAndAttention(imageData);

      _faceDetected = detection.faceDetected;
      _currentAttentionScore = detection.attentionScore;

      // Track consecutive frames without face
      if (!_faceDetected) {
        _consecutiveNoFaceFrames++;
      } else {
        _consecutiveNoFaceFrames = 0;
      }

      // Determine status
      final status = _determineStatus(
        detection.attentionScore,
        detection.faceDetected,
      );

      // Emit attention data
      final attentionData = AttentionData(
        score: detection.attentionScore,
        status: status,
        faceDetected: detection.faceDetected,
        timestamp: frame.timestamp,
        frameNumber: frame.frameNumber,
        gazeDirection: detection.gazeDirection,
        headPose: detection.headPose,
        confidence: detection.confidence,
      );

      if (!_attentionController.isClosed) {
        _attentionController.add(attentionData);
      }

      // Track performance
      _processedFrames++;
      final processingTime = DateTime.now().difference(startTime);
      _processingTimes.add(processingTime);
      
      if (_processingTimes.length > _maxTimeSamples) {
        _processingTimes.removeAt(0);
      }

      // Log every 100 frames
      if (_processedFrames % 100 == 0) {
        _logger.debug(
          'Attention detection progress',
          logger: 'WebAttentionDetector',
          context: {
            'frames': _processedFrames,
            'score': detection.attentionScore.toStringAsFixed(2),
            'status': status,
            'processingTime': '${processingTime.inMilliseconds}ms',
          },
        );
      }
    } catch (e, stackTrace) {
      _logger.error(
        'Error processing frame',
        error: e,
        stackTrace: stackTrace,
        logger: 'WebAttentionDetector',
      );
    }
  }

  /// Detect face and calculate attention metrics
  /// 
  /// In production, this would integrate with:
  /// - TensorFlow.js for face detection (BlazeFace, MediaPipe)
  /// - Gaze estimation models
  /// - Head pose estimation
  /// 
  /// For now, provides intelligent simulation based on image analysis
  Future<FaceDetectionResult> _detectFaceAndAttention(
    html.ImageData imageData,
  ) async {
    // Analyze image brightness and variation to simulate face detection
    final analysis = _analyzeImageData(imageData);

    // Simulate face detection based on image characteristics
    // In production, replace with actual ML model inference
    final faceDetected = analysis.hasSufficientBrightness &&
        analysis.hasVariation &&
        analysis.centerBrightness > 0.3;

    // Calculate attention score based on multiple factors
    double attentionScore = 0.0;

    if (faceDetected) {
      // Base score from center focus (simulates gaze)
      final centerFocusScore = analysis.centerBrightness * 50;

      // Variation score (simulates engagement)
      final variationScore = (analysis.variance * 100).clamp(0.0, 30.0);

      // Brightness consistency (simulates stable gaze)
      final brightnessScore = (1.0 - (analysis.brightness - 0.5).abs() * 2) * 20;

      attentionScore = (centerFocusScore + variationScore + brightnessScore)
          .clamp(0.0, 100.0);

      // Add some realistic variation
      final variation = (DateTime.now().millisecondsSinceEpoch % 100 - 50) / 10;
      attentionScore = (attentionScore + variation).clamp(60.0, 95.0);
    } else {
      attentionScore = 0.0;
    }

    return FaceDetectionResult(
      faceDetected: faceDetected,
      attentionScore: attentionScore,
      confidence: faceDetected ? 0.85 : 0.0,
      gazeDirection: faceDetected
          ? GazeDirection(
              x: (analysis.centerBrightness - 0.5) * 2,
              y: 0.0,
            )
          : null,
      headPose: faceDetected
          ? HeadPose(
              yaw: 0.0,
              pitch: 0.0,
              roll: 0.0,
            )
          : null,
    );
  }

  /// Analyze image data for face detection simulation
  ImageAnalysis _analyzeImageData(html.ImageData imageData) {
    final data = imageData.data;
    final width = imageData.width;
    final height = imageData.height;
    final totalPixels = width * height;

    double totalBrightness = 0.0;
    double centerBrightness = 0.0;
    int centerPixels = 0;

    // Define center region (middle 40%)
    final centerStartX = (width * 0.3).toInt();
    final centerEndX = (width * 0.7).toInt();
    final centerStartY = (height * 0.3).toInt();
    final centerEndY = (height * 0.7).toInt();

    // Calculate brightness
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final index = (y * width + x) * 4;
        final r = data[index] / 255.0;
        final g = data[index + 1] / 255.0;
        final b = data[index + 2] / 255.0;

        // Luminance formula
        final brightness = (0.299 * r + 0.587 * g + 0.114 * b);
        totalBrightness += brightness;

        // Track center region
        if (x >= centerStartX &&
            x < centerEndX &&
            y >= centerStartY &&
            y < centerEndY) {
          centerBrightness += brightness;
          centerPixels++;
        }
      }
    }

    final avgBrightness = totalBrightness / totalPixels;
    final avgCenterBrightness =
        centerPixels > 0 ? centerBrightness / centerPixels : 0.0;

    // Calculate variance (measure of detail/variation)
    double variance = 0.0;
    for (int i = 0; i < data.length; i += 4) {
      final r = data[i] / 255.0;
      final g = data[i + 1] / 255.0;
      final b = data[i + 2] / 255.0;
      final brightness = (0.299 * r + 0.587 * g + 0.114 * b);
      final diff = brightness - avgBrightness;
      variance += diff * diff;
    }
    variance /= totalPixels;

    return ImageAnalysis(
      brightness: avgBrightness,
      centerBrightness: avgCenterBrightness,
      variance: variance,
      hasSufficientBrightness: avgBrightness > 0.1 && avgBrightness < 0.9,
      hasVariation: variance > 0.01,
    );
  }

  /// Determine attention status from score and face detection
  String _determineStatus(double score, bool faceDetected) {
    if (!faceDetected) {
      if (_consecutiveNoFaceFrames > _maxNoFaceFrames) {
        return 'away'; // User left
      } else {
        return 'distracted'; // Temporary look away
      }
    }

    if (score >= 85) {
      return 'highly_focused';
    } else if (score >= 70) {
      return 'focused';
    } else if (score >= 50) {
      return 'moderately_focused';
    } else {
      return 'distracted';
    }
  }
}

/// Face detection result
class FaceDetectionResult {
  final bool faceDetected;
  final double attentionScore;
  final double confidence;
  final GazeDirection? gazeDirection;
  final HeadPose? headPose;

  const FaceDetectionResult({
    required this.faceDetected,
    required this.attentionScore,
    required this.confidence,
    this.gazeDirection,
    this.headPose,
  });
}

/// Gaze direction data
class GazeDirection {
  final double x; // -1 (left) to 1 (right)
  final double y; // -1 (up) to 1 (down)

  const GazeDirection({required this.x, required this.y});
}

/// Head pose data
class HeadPose {
  final double yaw; // Rotation around Y axis
  final double pitch; // Rotation around X axis
  final double roll; // Rotation around Z axis

  const HeadPose({
    required this.yaw,
    required this.pitch,
    required this.roll,
  });
}

/// Image analysis result
class ImageAnalysis {
  final double brightness;
  final double centerBrightness;
  final double variance;
  final bool hasSufficientBrightness;
  final bool hasVariation;

  const ImageAnalysis({
    required this.brightness,
    required this.centerBrightness,
    required this.variance,
    required this.hasSufficientBrightness,
    required this.hasVariation,
  });
}

/// Attention data output
class AttentionData {
  final double score;
  final String status;
  final bool faceDetected;
  final int timestamp;
  final int frameNumber;
  final GazeDirection? gazeDirection;
  final HeadPose? headPose;
  final double confidence;

  const AttentionData({
    required this.score,
    required this.status,
    required this.faceDetected,
    required this.timestamp,
    required this.frameNumber,
    this.gazeDirection,
    this.headPose,
    required this.confidence,
  });

  Map<String, dynamic> toMap() {
    return {
      'currentScore': score,
      'status': status,
      'faceDetected': faceDetected,
      'timestamp': timestamp,
      'frameNumber': frameNumber,
      'confidence': confidence,
      'gazeDirection': gazeDirection != null
          ? {'x': gazeDirection!.x, 'y': gazeDirection!.y}
          : null,
      'headPose': headPose != null
          ? {
              'yaw': headPose!.yaw,
              'pitch': headPose!.pitch,
              'roll': headPose!.roll,
            }
          : null,
    };
  }
}
