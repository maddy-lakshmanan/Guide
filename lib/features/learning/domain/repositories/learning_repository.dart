import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../data/models/lesson_progress_model.dart';
import '../../data/models/offline_content_model.dart';

/// Abstract repository for learning operations
/// 
/// This follows the repository pattern from Clean Architecture,
/// defining the contract that data layer implementations must follow.
abstract class LearningRepository {
  /// Get lesson progress for a specific user and lesson
  /// 
  /// Returns [Right(LessonProgressModel)] on success, [Left(Failure)] on error
  Future<Either<Failure, LessonProgressModel>> getLessonProgress({
    required String userId,
    required String lessonId,
  });

  /// Get all lesson progress for a user
  /// 
  /// Returns [Right(List<LessonProgressModel>)] on success, [Left(Failure)] on error
  Future<Either<Failure, List<LessonProgressModel>>> getAllLessonProgress(String userId);

  /// Update or create lesson progress
  /// 
  /// Returns [Right(LessonProgressModel)] on success, [Left(Failure)] on error
  Future<Either<Failure, LessonProgressModel>> updateLessonProgress(
    LessonProgressModel progress,
  );

  /// Mark a lesson as completed
  /// 
  /// Returns [Right(LessonProgressModel)] on success, [Left(Failure)] on error
  Future<Either<Failure, LessonProgressModel>> completeLesson({
    required String userId,
    required String lessonId,
    required int xpEarned,
    required int starsEarned,
  });

  /// Delete lesson progress
  /// 
  /// Returns [Right(void)] on success, [Left(Failure)] on error
  Future<Either<Failure, void>> deleteLessonProgress({
    required String userId,
    required String lessonId,
  });

  /// Cache offline content
  /// 
  /// Returns [Right(OfflineContentModel)] on success, [Left(Failure)] on error
  Future<Either<Failure, OfflineContentModel>> cacheContent(
    OfflineContentModel content,
  );

  /// Get cached content by content ID
  /// 
  /// Returns [Right(OfflineContentModel)] on success, [Left(Failure)] on error
  Future<Either<Failure, OfflineContentModel>> getCachedContent(String contentId);

  /// Get all cached content
  /// 
  /// Returns [Right(List<OfflineContentModel>)] on success, [Left(Failure)] on error
  Future<Either<Failure, List<OfflineContentModel>>> getAllCachedContent();

  /// Delete cached content
  /// 
  /// Returns [Right(void)] on success, [Left(Failure)] on error
  Future<Either<Failure, void>> deleteCachedContent(String contentId);

  /// Clear all cached content
  /// 
  /// Returns [Right(int)] (number of items cleared) on success, [Left(Failure)] on error
  Future<Either<Failure, int>> clearAllCache();

  /// Get total cache size in bytes
  /// 
  /// Returns [Right(int)] on success, [Left(Failure)] on error
  Future<Either<Failure, int>> getCacheSize();
}
