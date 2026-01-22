import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../data/models/offline_content_model.dart';
import '../repositories/learning_repository.dart';

/// Use case for getting cached content
class GetCachedContent {
  final LearningRepository repository;

  GetCachedContent(this.repository);

  Future<Either<Failure, OfflineContentModel>> call(String contentId) {
    return repository.getCachedContent(contentId);
  }
}
