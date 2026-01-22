import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/constants/hive_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/lesson_progress_model.dart';

/// Local data source for learning progress operations using Hive
class LearningLocalDataSource {
  late Box<LessonProgressModel> _progressBox;
  bool _isInitialized = false;

  /// Initialize the data source
  Future<void> init() async {
    if (_isInitialized) return;
    
    try {
      _progressBox = await Hive.openBox<LessonProgressModel>(
        HiveConstants.lessonProgressBox,
      );
      _isInitialized = true;
    } catch (e) {
      throw CacheException(message: 'Failed to initialize learning data source: $e');
    }
  }

  void _ensureInitialized() {
    if (!_isInitialized) {
      throw CacheException(message: 'LearningLocalDataSource not initialized');
    }
  }

  /// Generate key for lesson progress
  String _getProgressKey(String userId, String lessonId) {
    return '${userId}_$lessonId';
  }

  /// Get lesson progress
  LessonProgressModel? getLessonProgress({
    required String userId,
    required String lessonId,
  }) {
    _ensureInitialized();
    final key = _getProgressKey(userId, lessonId);
    return _progressBox.get(key);
  }

  /// Get all lesson progress for a user
  List<LessonProgressModel> getAllLessonProgress(String userId) {
    _ensureInitialized();
    return _progressBox.values
        .where((progress) => progress.userId == userId)
        .toList();
  }

  /// Save or update lesson progress
  Future<LessonProgressModel> saveLessonProgress(
    LessonProgressModel progress,
  ) async {
    _ensureInitialized();
    try {
      final key = _getProgressKey(progress.userId, progress.lessonId);
      await _progressBox.put(key, progress);
      return progress;
    } catch (e) {
      throw CacheException(message: 'Failed to save lesson progress: $e');
    }
  }

  /// Delete lesson progress
  Future<void> deleteLessonProgress({
    required String userId,
    required String lessonId,
  }) async {
    _ensureInitialized();
    try {
      final key = _getProgressKey(userId, lessonId);
      await _progressBox.delete(key);
    } catch (e) {
      throw CacheException(message: 'Failed to delete lesson progress: $e');
    }
  }

  /// Close the data source
  Future<void> close() async {
    if (_isInitialized) {
      await _progressBox.close();
      _isInitialized = false;
    }
  }
}
