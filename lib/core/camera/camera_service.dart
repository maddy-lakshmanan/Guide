/// Abstract camera service interface for cross-platform camera operations
/// 
/// Provides a unified API for camera initialization, frame capture, and lifecycle
/// management across different platforms (mobile, web, desktop).
abstract class CameraService {
  /// Check if camera is supported on current platform
  bool get isSupported;

  /// Check if camera is currently active
  bool get isActive;

  /// Get current camera state
  CameraState get state;

  /// Initialize camera with specified configuration
  /// 
  /// Returns true if initialization successful, false otherwise.
  /// Throws [CameraException] if critical error occurs.
  Future<bool> initialize({
    CameraQuality quality = CameraQuality.medium,
    CameraFacing facing = CameraFacing.front,
  });

  /// Request camera permissions from user
  /// 
  /// Returns [PermissionResult] indicating permission status.
  /// On web, this triggers browser permission prompt.
  Future<PermissionResult> requestPermissions();

  /// Start camera preview and streaming
  /// 
  /// Must call [initialize] first before starting.
  /// Throws [CameraException] if camera not initialized.
  Future<void> start();

  /// Stop camera preview and release resources
  Future<void> stop();

  /// Dispose all resources and cleanup
  /// 
  /// Should be called when camera is no longer needed.
  /// After dispose, service cannot be reused.
  Future<void> dispose();

  /// Capture single frame from camera
  /// 
  /// Returns raw image data in specified format.
  /// Throws [CameraException] if camera not active.
  Future<CameraFrame?> captureFrame();

  /// Get stream of camera frames for real-time processing
  /// 
  /// Emits frames at specified [fps] rate.
  /// Stream ends when camera is stopped.
  Stream<CameraFrame> getFrameStream({int fps = 30});

  /// Get camera capabilities (resolution, fps ranges, etc.)
  Future<CameraCapabilities> getCapabilities();

  /// Switch between front/back camera (mobile only)
  Future<void> switchCamera();
}

/// Camera states
enum CameraState {
  /// Camera not initialized
  uninitialized,

  /// Initializing camera
  initializing,

  /// Camera ready but not streaming
  ready,

  /// Camera actively streaming
  streaming,

  /// Error state
  error,

  /// Disposed state
  disposed,
}

/// Camera quality presets
enum CameraQuality {
  /// 320x240 - Low bandwidth
  low,

  /// 640x480 - Balanced
  medium,

  /// 1280x720 - HD
  high,

  /// 1920x1080 - Full HD
  veryHigh,
}

/// Camera facing direction
enum CameraFacing {
  /// Front-facing (selfie) camera
  front,

  /// Back-facing camera
  back,
}

/// Permission result
class PermissionResult {
  final bool granted;
  final String? denialReason;
  final bool permanentlyDenied;

  const PermissionResult({
    required this.granted,
    this.denialReason,
    this.permanentlyDenied = false,
  });

  factory PermissionResult.granted() => const PermissionResult(granted: true);

  factory PermissionResult.denied(String reason, {bool permanent = false}) =>
      PermissionResult(
        granted: false,
        denialReason: reason,
        permanentlyDenied: permanent,
      );
}

/// Camera frame data
class CameraFrame {
  /// Frame timestamp in milliseconds
  final int timestamp;

  /// Frame width in pixels
  final int width;

  /// Frame height in pixels
  final int height;

  /// Raw image data (format depends on platform)
  final dynamic data;

  /// Frame format (RGBA, YUV, etc.)
  final String format;

  /// Frame number in sequence
  final int frameNumber;

  const CameraFrame({
    required this.timestamp,
    required this.width,
    required this.height,
    required this.data,
    required this.format,
    required this.frameNumber,
  });
}

/// Camera capabilities
class CameraCapabilities {
  final List<String> supportedResolutions;
  final List<int> supportedFpsRanges;
  final bool supportsFaceDetection;
  final bool supportsAutoFocus;
  final bool supportsFlash;
  final String deviceId;
  final String label;

  const CameraCapabilities({
    required this.supportedResolutions,
    required this.supportedFpsRanges,
    required this.supportsFaceDetection,
    required this.supportsAutoFocus,
    required this.supportsFlash,
    required this.deviceId,
    required this.label,
  });
}

/// Camera exception
class CameraException implements Exception {
  final String code;
  final String message;
  final dynamic details;

  const CameraException({
    required this.code,
    required this.message,
    this.details,
  });

  @override
  String toString() => 'CameraException($code): $message';

  // Common error codes
  static const String notSupported = 'NOT_SUPPORTED';
  static const String permissionDenied = 'PERMISSION_DENIED';
  static const String notInitialized = 'NOT_INITIALIZED';
  static const String alreadyInitialized = 'ALREADY_INITIALIZED';
  static const String deviceNotFound = 'DEVICE_NOT_FOUND';
  static const String initializationFailed = 'INITIALIZATION_FAILED';
  static const String captureFailed = 'CAPTURE_FAILED';
  static const String streamError = 'STREAM_ERROR';
}
