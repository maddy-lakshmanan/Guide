import 'package:equatable/equatable.dart';

/// Base class for failures
abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure({
    required this.message,
    this.code,
  });

  @override
  List<Object?> get props => [message, code];
}

/// Failure for cache-related errors
class CacheFailure extends Failure {
  const CacheFailure({required String message})
      : super(message: message, code: 'CACHE_FAILURE');
}

/// Failure for authentication errors
class AuthenticationFailure extends Failure {
  const AuthenticationFailure({required String message})
      : super(message: message, code: 'AUTH_FAILURE');
}

/// Failure for network errors
class NetworkFailure extends Failure {
  const NetworkFailure({required String message})
      : super(message: message, code: 'NETWORK_FAILURE');
}

/// Failure for database errors
class DatabaseFailure extends Failure {
  const DatabaseFailure({required String message})
      : super(message: message, code: 'DATABASE_FAILURE');
}

/// Failure for validation errors
class ValidationFailure extends Failure {
  const ValidationFailure({required String message})
      : super(message: message, code: 'VALIDATION_FAILURE');
}

/// Failure for permission errors
class PermissionFailure extends Failure {
  const PermissionFailure({required String message})
      : super(message: message, code: 'PERMISSION_FAILURE');
}

/// Failure for attention monitoring errors
class AttentionMonitoringFailure extends Failure {
  const AttentionMonitoringFailure({required String message})
      : super(message: message, code: 'ATTENTION_FAILURE');
}

/// Failure for NLU processing errors
class NLUFailure extends Failure {
  const NLUFailure({required String message})
      : super(message: message, code: 'NLU_FAILURE');
}

/// Failure for platform channel errors
class PlatformChannelFailure extends Failure {
  const PlatformChannelFailure({required String message})
      : super(message: message, code: 'PLATFORM_CHANNEL_FAILURE');
}

/// Generic server failure
class ServerFailure extends Failure {
  const ServerFailure({required String message})
      : super(message: message, code: 'SERVER_FAILURE');
}

/// Unexpected/unknown failure
class UnexpectedFailure extends Failure {
  const UnexpectedFailure({required String message})
      : super(message: message, code: 'UNEXPECTED_FAILURE');
}
