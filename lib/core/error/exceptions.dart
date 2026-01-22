/// Custom exception class to avoid conflicts with PlatformException
class GPException implements Exception {
  final String message;
  final String? code;
  final dynamic details;

  const GPException({
    required this.message,
    this.code,
    this.details,
  });

  @override
  String toString() {
    if (code != null) {
      return 'GPException[$code]: $message';
    }
    return 'GPException: $message';
  }
}

/// Exception thrown when cache operations fail
class CacheException extends GPException {
  const CacheException({
    required String message,
    dynamic details,
  }) : super(
          message: message,
          code: 'CACHE_ERROR',
          details: details,
        );
}

/// Exception thrown when authentication fails
class AuthenticationException extends GPException {
  const AuthenticationException({
    required String message,
    dynamic details,
  }) : super(
          message: message,
          code: 'AUTH_ERROR',
          details: details,
        );
}

/// Exception thrown when NLU processing fails
class NLUException extends GPException {
  const NLUException({
    required String message,
    dynamic details,
  }) : super(
          message: message,
          code: 'NLU_ERROR',
          details: details,
        );
}

/// Exception thrown when attention monitoring fails
class AttentionMonitoringException extends GPException {
  const AttentionMonitoringException({
    required String message,
    dynamic details,
  }) : super(
          message: message,
          code: 'ATTENTION_ERROR',
          details: details,
        );
}

/// Exception thrown when network operations fail
class NetworkException extends GPException {
  const NetworkException({
    required String message,
    dynamic details,
  }) : super(
          message: message,
          code: 'NETWORK_ERROR',
          details: details,
        );
}

/// Exception thrown when database operations fail
class DatabaseException extends GPException {
  const DatabaseException({
    required String message,
    dynamic details,
  }) : super(
          message: message,
          code: 'DATABASE_ERROR',
          details: details,
        );
}

/// Exception thrown when permission is denied
class PermissionDeniedException extends GPException {
  const PermissionDeniedException({
    required String message,
    dynamic details,
  }) : super(
          message: message,
          code: 'PERMISSION_DENIED',
          details: details,
        );
}

/// Exception thrown when validation fails
class ValidationException extends GPException {
  const ValidationException({
    required String message,
    dynamic details,
  }) : super(
          message: message,
          code: 'VALIDATION_ERROR',
          details: details,
        );
}

/// Exception thrown when platform channel communication fails
class PlatformChannelException extends GPException {
  const PlatformChannelException({
    required String message,
    dynamic details,
  }) : super(
          message: message,
          code: 'PLATFORM_CHANNEL_ERROR',
          details: details,
        );
}
