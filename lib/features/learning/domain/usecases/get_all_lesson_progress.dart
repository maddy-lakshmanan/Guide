import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../data/models/lesson_progress_model.dart';
import '../repositories/learning_repository.dart';

/// Use case for getting all lesson progress for a user
class GetAllLessonProgress {
  final LearningRepository repository;

  GetAllLessonProgress(this.repository);

  Future<Either<Failure, List<LessonProgressModel>>> call(String userId) {
    return repository.getAllLessonProgress(userId);
  }
}
