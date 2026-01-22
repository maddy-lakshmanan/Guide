import 'dart:async';
import 'dart:html' as html;
import 'dart:ui' as ui;
// ignore: depend_on_referenced_packages
import 'dart:ui_web' as ui_web;
import 'package:flutter/foundation.dart';
import '../camera_service.dart';
import '../../utils/logger.dart';

/// Web-specific camera service implementation using WebRTC APIs
/// 
/// Uses MediaDevices.getUserMedia() for camera access and Canvas API
/// for frame capture. Implements robust error handling and browser
/// compatibility checks.
class WebCameraService implements CameraService {
  final _logger = AppLogger();
  
  // State management
  CameraState _state = CameraState.uninitialized;
  html.MediaStream? _mediaStream;
  html.VideoElement? _videoElement;
  String? _viewId;
  
  // Configuration
  CameraQuality _quality = CameraQuality.medium;
  CameraFacing _facing = CameraFacing.front;
  
  // Frame capture
  html.CanvasElement? _canvas;
  html.CanvasRenderingContext2D? _canvasContext;
  Timer? _frameTimer;
  final _frameController = StreamController<CameraFrame>.broadcast();
  int _frameNumber = 0;
  
  // Performance tracking
  DateTime? _lastFrameTime;
  int _capturedFrames = 0;
  
  @override
  bool get isSupported {
    try {
      return html.window.navigator.mediaDevices != null &&
          html.window.navigator.mediaDevices!.getUserMedia != null;
    } catch (e) {
      _logger.warning(
        'Camera API not available',
        logger: 'WebCameraService',
      );
      return false;
    }
  }

  @override
  bool get isActive => _state == CameraState.streaming;

  @override
  CameraState get state => _state;

  /// Get video element for UI embedding
  String? get viewId => _viewId;

  @override
  Future<bool> initialize({
    CameraQuality quality = CameraQuality.medium,
    CameraFacing facing = CameraFacing.front,
  }) async {
    if (_state == CameraState.streaming || _state == CameraState.ready) {
      throw const CameraException(
        code: CameraException.alreadyInitialized,
        message: 'Camera already initialized',
      );
    }

    if (!isSupported) {
      throw const CameraException(
        code: CameraException.notSupported,
        message: 'Camera not supported on this browser',
      );
    }

    try {
      _state = CameraState.initializing;
      _quality = quality;
      _facing = facing;

      _logger.info(
        'Initializing web camera',
        logger: 'WebCameraService',
        context: {
          'quality': quality.name,
          'facing': facing.name,
        },
      );

      // Create video element
      _videoElement = html.VideoElement()
        ..autoplay = true
        ..muted = true
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.objectFit = 'cover';

      // Set playsinline attribute (note: lowercase)
      _videoElement!.setAttribute('playsinline', 'true');

      // Register view factory
      _viewId = 'camera-view-${DateTime.now().millisecondsSinceEpoch}';
      ui_web.platformViewRegistry.registerViewFactory(
        _viewId!,
        (int viewId) => _videoElement!,
      );

      // Initialize canvas for frame capture
      final resolution = _getResolution(quality);
      _canvas = html.CanvasElement(
        width: resolution['width'],
        height: resolution['height'],
      );
      _canvasContext = _canvas!.getContext('2d') as html.CanvasRenderingContext2D?;

      _state = CameraState.ready;

      _logger.info(
        'Web camera initialized',
        logger: 'WebCameraService',
        context: {
          'viewId': _viewId,
          'resolution': '${resolution['width']}x${resolution['height']}',
        },
      );

      return true;
    } catch (e, stackTrace) {
      _state = CameraState.error;
      
      _logger.error(
        'Failed to initialize camera',
        error: e,
        stackTrace: stackTrace,
        logger: 'WebCameraService',
      );

      throw CameraException(
        code: CameraException.initializationFailed,
        message: 'Failed to initialize camera: $e',
        details: e,
      );
    }
  }

  @override
  Future<PermissionResult> requestPermissions() async {
    if (!isSupported) {
      return PermissionResult.denied(
        'Camera not supported on this browser',
        permanent: true,
      );
    }

    try {
      _logger.info(
        'Requesting camera permissions',
        logger: 'WebCameraService',
      );

      final constraints = _buildConstraints();
      _mediaStream = await html.window.navigator.mediaDevices!
          .getUserMedia(constraints);

      if (_mediaStream != null && _mediaStream!.getVideoTracks().isNotEmpty) {
        _logger.info(
          'Camera permissions granted',
          logger: 'WebCameraService',
          context: {
            'videoTracks': _mediaStream!.getVideoTracks().length,
          },
        );

        return PermissionResult.granted();
      } else {
        throw Exception('No video tracks available');
      }
    } catch (e) {
      _logger.warning(
        'Camera permission denied',
        logger: 'WebCameraService',
      );

      final errorMessage = _parsePermissionError(e);
      
      return PermissionResult.denied(
        errorMessage,
        permanent: errorMessage.contains('permanently'),
      );
    }
  }

  @override
  Future<void> start() async {
    if (_state == CameraState.streaming) {
      _logger.debug(
        'Camera already streaming',
        logger: 'WebCameraService',
      );
      return;
    }

    if (_state != CameraState.ready && _state != CameraState.initializing) {
      throw const CameraException(
        code: CameraException.notInitialized,
        message: 'Camera not initialized. Call initialize() first.',
      );
    }

    try {
      _logger.info(
        'Starting camera stream',
        logger: 'WebCameraService',
      );

      // Request permissions and get stream if not already available
      if (_mediaStream == null) {
        final permissionResult = await requestPermissions();
        if (!permissionResult.granted) {
          throw CameraException(
            code: CameraException.permissionDenied,
            message: 'Camera permission denied: ${permissionResult.denialReason}',
          );
        }
      }

      // Attach stream to video element
      if (_videoElement != null && _mediaStream != null) {
        _videoElement!.srcObject = _mediaStream;
        await _videoElement!.play();

        // Wait for video to be ready
        await _waitForVideoReady();

        _state = CameraState.streaming;
        _frameNumber = 0;
        _capturedFrames = 0;
        _lastFrameTime = DateTime.now();

        _logger.info(
          'Camera streaming started',
          logger: 'WebCameraService',
          context: {
            'videoWidth': _videoElement!.videoWidth,
            'videoHeight': _videoElement!.videoHeight,
          },
        );
      }
    } catch (e, stackTrace) {
      _state = CameraState.error;
      
      _logger.error(
        'Failed to start camera',
        error: e,
        stackTrace: stackTrace,
        logger: 'WebCameraService',
      );

      throw CameraException(
        code: CameraException.streamError,
        message: 'Failed to start camera stream: $e',
        details: e,
      );
    }
  }

  @override
  Future<void> stop() async {
    try {
      _logger.info(
        'Stopping camera stream',
        logger: 'WebCameraService',
      );

      // Stop frame capture timer
      _frameTimer?.cancel();
      _frameTimer = null;

      // Stop all media tracks
      _mediaStream?.getTracks().forEach((track) {
        track.stop();
        _logger.debug(
          'Stopped media track',
          logger: 'WebCameraService',
          context: {'trackId': track.id, 'kind': track.kind},
        );
      });

      // Clear video source
      if (_videoElement != null) {
        _videoElement!.srcObject = null;
        _videoElement!.pause();
      }

      _mediaStream = null;
      _state = CameraState.ready;

      // Log performance metrics
      if (_capturedFrames > 0 && _lastFrameTime != null) {
        final duration = DateTime.now().difference(_lastFrameTime!).inSeconds;
        final fps = duration > 0 ? _capturedFrames / duration : 0;
        
        _logger.info(
          'Camera stopped - Performance metrics',
          logger: 'WebCameraService',
          context: {
            'totalFrames': _capturedFrames,
            'averageFps': fps.toStringAsFixed(2),
            'duration': '${duration}s',
          },
        );
      }
    } catch (e, stackTrace) {
      _logger.error(
        'Error stopping camera',
        error: e,
        stackTrace: stackTrace,
        logger: 'WebCameraService',
      );
    }
  }

  @override
  Future<void> dispose() async {
    try {
      _logger.info(
        'Disposing web camera service',
        logger: 'WebCameraService',
      );

      await stop();
      
      // Close frame stream
      await _frameController.close();

      // Clear references
      _canvas = null;
      _canvasContext = null;
      _videoElement = null;
      _viewId = null;

      _state = CameraState.disposed;

      _logger.info(
        'Web camera service disposed',
        logger: 'WebCameraService',
      );
    } catch (e, stackTrace) {
      _logger.error(
        'Error disposing camera',
        error: e,
        stackTrace: stackTrace,
        logger: 'WebCameraService',
      );
    }
  }

  @override
  Future<CameraFrame?> captureFrame() async {
    if (_state != CameraState.streaming) {
      throw const CameraException(
        code: CameraException.notInitialized,
        message: 'Camera not streaming. Call start() first.',
      );
    }

    if (_videoElement == null || _canvas == null || _canvasContext == null) {
      throw const CameraException(
        code: CameraException.captureFailed,
        message: 'Camera components not initialized',
      );
    }

    try {
      // Draw video frame to canvas
      _canvasContext!.drawImageScaled(
        _videoElement!,
        0,
        0,
        _canvas!.width!,
        _canvas!.height!,
      );

      // Get image data
      final imageData = _canvasContext!.getImageData(
        0,
        0,
        _canvas!.width!,
        _canvas!.height!,
      );

      _frameNumber++;
      _capturedFrames++;

      final frame = CameraFrame(
        timestamp: DateTime.now().millisecondsSinceEpoch,
        width: _canvas!.width!,
        height: _canvas!.height!,
        data: imageData,
        format: 'RGBA',
        frameNumber: _frameNumber,
      );

      // Log every 100 frames
      if (_frameNumber % 100 == 0) {
        _logger.debug(
          'Frame captured',
          logger: 'WebCameraService',
          context: {
            'frameNumber': _frameNumber,
            'resolution': '${frame.width}x${frame.height}',
          },
        );
      }

      return frame;
    } catch (e, stackTrace) {
      _logger.error(
        'Failed to capture frame',
        error: e,
        stackTrace: stackTrace,
        logger: 'WebCameraService',
      );

      throw CameraException(
        code: CameraException.captureFailed,
        message: 'Failed to capture frame: $e',
        details: e,
      );
    }
  }

  @override
  Stream<CameraFrame> getFrameStream({int fps = 30}) {
    if (_state != CameraState.streaming) {
      throw const CameraException(
        code: CameraException.notInitialized,
        message: 'Camera not streaming. Call start() first.',
      );
    }

    // Cancel existing timer if any
    _frameTimer?.cancel();

    // Start periodic frame capture
    final interval = Duration(milliseconds: (1000 / fps).round());
    _frameTimer = Timer.periodic(interval, (timer) async {
      try {
        final frame = await captureFrame();
        if (frame != null && !_frameController.isClosed) {
          _frameController.add(frame);
        }
      } catch (e) {
        _logger.warning(
          'Error in frame stream',
          logger: 'WebCameraService',
        );
      }
    });

    _logger.info(
      'Frame stream started',
      logger: 'WebCameraService',
      context: {'fps': fps, 'interval': '${interval.inMilliseconds}ms'},
    );

    return _frameController.stream;
  }

  @override
  Future<CameraCapabilities> getCapabilities() async {
    if (!isSupported) {
      throw const CameraException(
        code: CameraException.notSupported,
        message: 'Camera not supported',
      );
    }

    try {
      final devices = await html.window.navigator.mediaDevices!.enumerateDevices();
      final videoDevices = devices.where((d) => d.kind == 'videoinput').toList();

      if (videoDevices.isEmpty) {
        throw const CameraException(
          code: CameraException.deviceNotFound,
          message: 'No video devices found',
        );
      }

      // Get first video device (usually front camera)
      final device = videoDevices.first;

      return CameraCapabilities(
        supportedResolutions: [
          '320x240',
          '640x480',
          '1280x720',
          '1920x1080',
        ],
        supportedFpsRanges: [15, 24, 30, 60],
        supportsFaceDetection: true, // Can use TensorFlow.js
        supportsAutoFocus: true,
        supportsFlash: false, // Web doesn't support flash
        deviceId: device.deviceId ?? 'unknown',
        label: device.label ?? 'Unknown Camera',
      );
    } catch (e, stackTrace) {
      _logger.error(
        'Failed to get capabilities',
        error: e,
        stackTrace: stackTrace,
        logger: 'WebCameraService',
      );

      throw CameraException(
        code: CameraException.deviceNotFound,
        message: 'Failed to get camera capabilities: $e',
        details: e,
      );
    }
  }

  @override
  Future<void> switchCamera() async {
    _logger.warning(
      'Camera switching not supported on web',
      logger: 'WebCameraService',
    );
    
    throw const CameraException(
      code: CameraException.notSupported,
      message: 'Camera switching not supported on web platform',
    );
  }

  // Private helper methods

  Map<String, dynamic> _buildConstraints() {
    final resolution = _getResolution(_quality);
    
    return {
      'video': {
        'width': {'ideal': resolution['width']},
        'height': {'ideal': resolution['height']},
        'facingMode': _facing == CameraFacing.front ? 'user' : 'environment',
        'frameRate': {'ideal': 30, 'max': 30},
      },
      'audio': false,
    };
  }

  Map<String, int> _getResolution(CameraQuality quality) {
    switch (quality) {
      case CameraQuality.low:
        return {'width': 320, 'height': 240};
      case CameraQuality.medium:
        return {'width': 640, 'height': 480};
      case CameraQuality.high:
        return {'width': 1280, 'height': 720};
      case CameraQuality.veryHigh:
        return {'width': 1920, 'height': 1080};
    }
  }

  String _parsePermissionError(dynamic error) {
    final errorStr = error.toString().toLowerCase();
    
    if (errorStr.contains('notfound') || errorStr.contains('not found')) {
      return 'No camera device found';
    } else if (errorStr.contains('notallowed') || errorStr.contains('permission denied')) {
      return 'Camera permission denied by user';
    } else if (errorStr.contains('notreadable')) {
      return 'Camera is already in use by another application';
    } else if (errorStr.contains('overconstrained')) {
      return 'Camera does not support requested constraints';
    } else if (errorStr.contains('notsupported') || errorStr.contains('not supported')) {
      return 'Camera not supported by browser';
    } else if (errorStr.contains('abort')) {
      return 'Camera access was aborted';
    } else {
      return 'Camera access failed: $error';
    }
  }

  Future<void> _waitForVideoReady() async {
    if (_videoElement == null) return;

    final completer = Completer<void>();
    var attempts = 0;
    const maxAttempts = 50; // 5 seconds max

    Timer.periodic(const Duration(milliseconds: 100), (timer) {
      attempts++;
      
      if (_videoElement!.readyState >= 2) {
        // HAVE_CURRENT_DATA or higher
        timer.cancel();
        if (!completer.isCompleted) {
          completer.complete();
        }
      } else if (attempts >= maxAttempts) {
        timer.cancel();
        if (!completer.isCompleted) {
          completer.completeError(
            const CameraException(
              code: CameraException.streamError,
              message: 'Video element not ready after timeout',
            ),
          );
        }
      }
    });

    return completer.future;
  }
}
