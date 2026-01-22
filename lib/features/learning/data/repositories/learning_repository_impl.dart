import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/repositories/learning_repository.dart';
import '../datasources/content_cache_datasource.dart';
import '../datasources/learning_local_datasource.dart';
import '../models/lesson_progress_model.dart';
import '../models/offline_content_model.dart';

/// Implementation of LearningRepository using local data sources
class LearningRepositoryImpl implements LearningRepository {
  final LearningLocalDataSource localDataSource;
  final ContentCacheDataSource cacheDataSource;

  LearningRepositoryImpl({
    required this.localDataSource,
    required this.cacheDataSource,
  });

  @override
  Future<Either<Failure, LessonProgressModel>> getLessonProgress({
    required String userId,
    required String lessonId,
  }) async {
    try {
      final progress = localDataSource.getLessonProgress(
        userId: userId,
        lessonId: lessonId,
      );
      
      if (progress == null) {
        return Left(CacheFailure(message: 'Lesson progress not found'));
      }
      
      return Right(progress);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, List<LessonProgressModel>>> getAllLessonProgress(
    String userId,
  ) async {
    try {
      final progressList = localDataSource.getAllLessonProgress(userId);
      return Right(progressList);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, LessonProgressModel>> updateLessonProgress(
    LessonProgressModel progress,
  ) async {
    try {
      final updated = await localDataSource.saveLessonProgress(progress);
      return Right(updated);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, LessonProgressModel>> completeLesson({
    required String userId,
    required String lessonId,
    required int xpEarned,
    required int starsEarned,
  }) async {
    try {
      // Get existing progress or create new
      final existing = localDataSource.getLessonProgress(
        userId: userId,
        lessonId: lessonId,
      );

      final completed = (existing ?? LessonProgressModel(
        userId: userId,
        lessonId: lessonId,
        progressPercentage: 0.0,
        xpEarned: 0,
        starsEarned: 0,
        completedSections: [],
        lastAccessedDate: DateTime.now().toIso8601String(),
      )).copyWith(
        progressPercentage: 100.0,
        xpEarned: xpEarned,
        starsEarned: starsEarned,
        lastAccessedDate: DateTime.now().toIso8601String(),
      );

      final saved = await localDataSource.saveLessonProgress(completed);
      return Right(saved);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteLessonProgress({
    required String userId,
    required String lessonId,
  }) async {
    try {
      await localDataSource.deleteLessonProgress(
        userId: userId,
        lessonId: lessonId,
      );
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, OfflineContentModel>> cacheContent(
    OfflineContentModel content,
  ) async {
    try {
      final cached = await cacheDataSource.cacheContent(content);
      return Right(cached);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, OfflineContentModel>> getCachedContent(
    String contentId,
  ) async {
    try {
      final content = cacheDataSource.getCachedContent(contentId);
      
      if (content == null) {
        return Left(CacheFailure(message: 'Content not found'));
      }
      
      return Right(content);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, List<OfflineContentModel>>> getAllCachedContent() async {
    try {
      final contentList = cacheDataSource.getAllCachedContent();
      return Right(contentList);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCachedContent(String contentId) async {
    try {
      await cacheDataSource.deleteCachedContent(contentId);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, int>> clearAllCache() async {
    try {
      final count = await cacheDataSource.clearAllCache();
      return Right(count);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, int>> getCacheSize() async {
    try {
      final size = cacheDataSource.getCacheSize();
      return Right(size);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: 'Unexpected error: $e'));
    }
  }
}
