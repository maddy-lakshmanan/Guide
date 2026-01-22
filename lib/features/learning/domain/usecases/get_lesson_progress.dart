import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../data/models/lesson_progress_model.dart';
import '../repositories/learning_repository.dart';

/// Use case for getting lesson progress
class GetLessonProgress {
  final LearningRepository repository;

  GetLessonProgress(this.repository);

  Future<Either<Failure, LessonProgressModel>> call({
    required String userId,
    required String lessonId,
  }) {
    return repository.getLessonProgress(
      userId: userId,
      lessonId: lessonId,
    );
  }
}
