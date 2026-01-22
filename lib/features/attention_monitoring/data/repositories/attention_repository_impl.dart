import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/attention_data.dart';
import '../../domain/repositories/attention_repository.dart';
import '../datasources/attention_local_datasource.dart';

/// Implementation of AttentionRepository using local data source
class AttentionRepositoryImpl implements AttentionRepository {
  final AttentionLocalDataSource localDataSource;

  AttentionRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, void>> saveAttentionData(AttentionData data) async {
    try {
      localDataSource.saveAttentionData(data);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, List<AttentionData>>> getSessionAttentionData(
    String sessionId,
  ) async {
    try {
      final data = localDataSource.getSessionAttentionData(sessionId);
      return Right(data);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, List<AttentionData>>> getAttentionDataByDateRange({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final data = localDataSource.getAttentionDataByDateRange(
        userId: userId,
        startDate: startDate,
        endDate: endDate,
      );
      return Right(data);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getAttentionStatistics({
    required String userId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final stats = localDataSource.calculateStatistics(
        userId: userId,
        startDate: startDate,
        endDate: endDate,
      );
      return Right(stats);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, int>> deleteSessionData(String sessionId) async {
    try {
      final count = localDataSource.deleteSessionData(sessionId);
      return Right(count);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, int>> deleteUserAttentionData(String userId) async {
    try {
      final count = localDataSource.deleteUserAttentionData(userId);
      return Right(count);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, String>> exportAttentionDataAsJson({
    required String userId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      List<AttentionData> data;

      if (startDate != null && endDate != null) {
        data = localDataSource.getAttentionDataByDateRange(
          userId: userId,
          startDate: startDate,
          endDate: endDate,
        );
      } else {
        data = localDataSource.getRecentAttentionHistory(
          userId: userId,
          limit: 10000,
        );
      }

      final json = localDataSource.exportAsJson(data);
      return Right(json);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, String>> exportAttentionDataAsCsv({
    required String userId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      List<AttentionData> data;

      if (startDate != null && endDate != null) {
        data = localDataSource.getAttentionDataByDateRange(
          userId: userId,
          startDate: startDate,
          endDate: endDate,
        );
      } else {
        data = localDataSource.getRecentAttentionHistory(
          userId: userId,
          limit: 10000,
        );
      }

      final csv = localDataSource.exportAsCsv(data);
      return Right(csv);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, List<AttentionData>>> getRecentAttentionHistory({
    required String userId,
    int limit = 100,
  }) async {
    try {
      final data = localDataSource.getRecentAttentionHistory(
        userId: userId,
        limit: limit,
      );
      return Right(data);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }
}
