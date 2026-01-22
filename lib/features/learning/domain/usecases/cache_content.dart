import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../data/models/offline_content_model.dart';
import '../repositories/learning_repository.dart';

/// Use case for caching content offline
class CacheContent {
  final LearningRepository repository;

  CacheContent(this.repository);

  Future<Either<Failure, OfflineContentModel>> call(
    OfflineContentModel content,
  ) {
    return repository.cacheContent(content);
  }
}
