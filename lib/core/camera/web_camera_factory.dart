// Conditional export based on platform
// Web platforms will use web_camera_service.dart
// Other platforms will use web_camera_service_stub.dart

export 'platform/web_camera_service_stub.dart'
    if (dart.library.html) 'platform/web_camera_service.dart';
