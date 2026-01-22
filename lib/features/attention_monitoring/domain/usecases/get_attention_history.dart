import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/attention_data.dart';
import '../repositories/attention_repository.dart';

/// Use case for getting attention history
class GetAttentionHistory {
  final AttentionRepository repository;

  GetAttentionHistory(this.repository);

  Future<Either<Failure, List<AttentionData>>> call({
    required String userId,
    int limit = 100,
  }) {
    return repository.getRecentAttentionHistory(
      userId: userId,
      limit: limit,
    );
  }
}
