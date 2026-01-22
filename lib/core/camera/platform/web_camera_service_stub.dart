import 'dart:async';
import 'camera_service.dart';
import '../../utils/logger.dart';

/// Stub implementation for non-web platforms
/// 
/// This implementation will be used on iOS/Android/Desktop platforms
/// where native camera implementations are used instead.
class WebCameraService implements CameraService {
  final _logger = AppLogger();

  @override
  bool get isSupported => false;

  @override
  bool get isActive => false;

  @override
  CameraState get state => CameraState.uninitialized;

  String? get viewId => null;

  @override
  Future<bool> initialize({
    CameraQuality quality = CameraQuality.medium,
    CameraFacing facing = CameraFacing.front,
  }) async {
    _logger.warning(
      'WebCameraService called on non-web platform',
      logger: 'WebCameraService',
    );
    
    throw const CameraException(
      code: CameraException.notSupported,
      message: 'Web camera service not available on this platform',
    );
  }

  @override
  Future<PermissionResult> requestPermissions() async {
    return PermissionResult.denied(
      'Web camera not available on this platform',
      permanent: true,
    );
  }

  @override
  Future<void> start() async {
    throw const CameraException(
      code: CameraException.notSupported,
      message: 'Web camera service not available on this platform',
    );
  }

  @override
  Future<void> stop() async {
    // No-op on non-web platforms
  }

  @override
  Future<void> dispose() async {
    // No-op on non-web platforms
  }

  @override
  Future<CameraFrame?> captureFrame() async {
    throw const CameraException(
      code: CameraException.notSupported,
      message: 'Web camera service not available on this platform',
    );
  }

  @override
  Stream<CameraFrame> getFrameStream({int fps = 30}) {
    throw const CameraException(
      code: CameraException.notSupported,
      message: 'Web camera service not available on this platform',
    );
  }

  @override
  Future<CameraCapabilities> getCapabilities() async {
    throw const CameraException(
      code: CameraException.notSupported,
      message: 'Web camera service not available on this platform',
    );
  }

  @override
  Future<void> switchCamera() async {
    throw const CameraException(
      code: CameraException.notSupported,
      message: 'Web camera service not available on this platform',
    );
  }
}
