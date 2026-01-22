import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/attention_data.dart';

/// Abstract repository for attention monitoring operations
/// 
/// This follows the repository pattern from Clean Architecture,
/// defining the contract that data layer implementations must follow.
abstract class AttentionRepository {
  /// Save attention data point
  /// 
  /// Returns [Right(void)] on success, [Left(Failure)] on error
  Future<Either<Failure, void>> saveAttentionData(AttentionData data);

  /// Get attention data for a specific session
  /// 
  /// Returns [Right(List<AttentionData>)] on success, [Left(Failure)] on error
  Future<Either<Failure, List<AttentionData>>> getSessionAttentionData(String sessionId);

  /// Get attention data for a user within a date range
  /// 
  /// Returns [Right(List<AttentionData>)] on success, [Left(Failure)] on error
  Future<Either<Failure, List<AttentionData>>> getAttentionDataByDateRange({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  });

  /// Get attention statistics for a user
  /// 
  /// Returns [Right(Map<String, dynamic>)] with statistics on success, [Left(Failure)] on error
  /// 
  /// Statistics include:
  /// - averageScore: double
  /// - totalSessions: int
  /// - totalDuration: Duration
  /// - focusedPercentage: double
  /// - distractedPercentage: double
  /// - idlePercentage: double
  Future<Either<Failure, Map<String, dynamic>>> getAttentionStatistics({
    required String userId,
    DateTime? startDate,
    DateTime? endDate,
  });

  /// Delete attention data for a session
  /// 
  /// Returns [Right(int)] (number of records deleted) on success, [Left(Failure)] on error
  Future<Either<Failure, int>> deleteSessionData(String sessionId);

  /// Delete all attention data for a user
  /// 
  /// Returns [Right(int)] (number of records deleted) on success, [Left(Failure)] on error
  Future<Either<Failure, int>> deleteUserAttentionData(String userId);

  /// Export attention data as JSON
  /// 
  /// Returns [Right(String)] (JSON string) on success, [Left(Failure)] on error
  Future<Either<Failure, String>> exportAttentionDataAsJson({
    required String userId,
    DateTime? startDate,
    DateTime? endDate,
  });

  /// Export attention data as CSV
  /// 
  /// Returns [Right(String)] (CSV string) on success, [Left(Failure)] on error
  Future<Either<Failure, String>> exportAttentionDataAsCsv({
    required String userId,
    DateTime? startDate,
    DateTime? endDate,
  });

  /// Get recent attention history (last N data points)
  /// 
  /// Returns [Right(List<AttentionData>)] on success, [Left(Failure)] on error
  Future<Either<Failure, List<AttentionData>>> getRecentAttentionHistory({
    required String userId,
    int limit = 100,
  });
}
