import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/nlu_result.dart';
import '../../domain/repositories/nlu_repository.dart';
import '../datasources/nlu_local_datasource.dart';

/// Implementation of NLURepository using local data source
class NLURepositoryImpl implements NLURepository {
  final NLULocalDataSource localDataSource;

  NLURepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, NLUResult>> processVoiceCommand({
    required String audioData,
    required String userId,
    String? sessionId,
  }) async {
    try {
      final result = await localDataSource.processVoiceCommand(
        audioData: audioData,
        userId: userId,
        sessionId: sessionId,
      );
      return Right(result);
    } on NLUException catch (e) {
      return Left(NLUFailure(message: e.message));
    } catch (e) {
      return Left(NLUFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, NLUResult>> processTextInput({
    required String text,
    required String userId,
    String? sessionId,
  }) async {
    try {
      final result = await localDataSource.processTextInput(
        text: text,
        userId: userId,
        sessionId: sessionId,
      );
      return Right(result);
    } on NLUException catch (e) {
      return Left(NLUFailure(message: e.message));
    } catch (e) {
      return Left(NLUFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> saveNLUResult(NLUResult result) async {
    try {
      localDataSource.saveNLUResult(result);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, List<NLUResult>>> getCommandHistory({
    required String userId,
    int limit = 50,
  }) async {
    try {
      final history = localDataSource.getCommandHistory(
        userId: userId,
        limit: limit,
      );
      return Right(history);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, List<NLUResult>>> getSessionCommandHistory(
    String sessionId,
  ) async {
    try {
      final history = localDataSource.getSessionCommandHistory(sessionId);
      return Right(history);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, int>> deleteUserCommandHistory(String userId) async {
    try {
      final count = localDataSource.deleteUserCommandHistory(userId);
      return Right(count);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, int>> deleteSessionCommandHistory(
    String sessionId,
  ) async {
    try {
      final count = localDataSource.deleteSessionCommandHistory(sessionId);
      return Right(count);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getModelInfo() async {
    try {
      final info = localDataSource.getModelInfo();
      return Right(info);
    } catch (e) {
      return Left(NLUFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> isModelReady() async {
    try {
      final ready = localDataSource.isModelReady();
      return Right(ready);
    } catch (e) {
      return Left(NLUFailure(message: 'Unexpected error: $e'));
    }
  }
}
