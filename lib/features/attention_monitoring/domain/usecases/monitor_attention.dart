import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/attention_data.dart';
import '../repositories/attention_repository.dart';

/// Use case for monitoring attention (saving attention data)
class MonitorAttention {
  final AttentionRepository repository;

  MonitorAttention(this.repository);

  Future<Either<Failure, void>> call(AttentionData data) {
    return repository.saveAttentionData(data);
  }
}
