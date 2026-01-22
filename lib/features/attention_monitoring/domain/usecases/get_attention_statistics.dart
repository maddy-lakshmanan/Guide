import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/attention_repository.dart';

/// Use case for getting attention statistics
class GetAttentionStatistics {
  final AttentionRepository repository;

  GetAttentionStatistics(this.repository);

  Future<Either<Failure, Map<String, dynamic>>> call({
    required String userId,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return repository.getAttentionStatistics(
      userId: userId,
      startDate: startDate,
      endDate: endDate,
    );
  }
}
