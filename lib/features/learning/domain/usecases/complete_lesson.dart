import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../data/models/lesson_progress_model.dart';
import '../repositories/learning_repository.dart';

/// Use case for completing a lesson
class CompleteLesson {
  final LearningRepository repository;

  CompleteLesson(this.repository);

  Future<Either<Failure, LessonProgressModel>> call({
    required String userId,
    required String lessonId,
    required int xpEarned,
    required int starsEarned,
  }) {
    return repository.completeLesson(
      userId: userId,
      lessonId: lessonId,
      xpEarned: xpEarned,
      starsEarned: starsEarned,
    );
  }
}
