import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../data/models/lesson_progress_model.dart';
import '../repositories/learning_repository.dart';

/// Use case for updating lesson progress
class UpdateProgress {
  final LearningRepository repository;

  UpdateProgress(this.repository);

  Future<Either<Failure, LessonProgressModel>> call(
    LessonProgressModel progress,
  ) {
    return repository.updateLessonProgress(progress);
  }
}
