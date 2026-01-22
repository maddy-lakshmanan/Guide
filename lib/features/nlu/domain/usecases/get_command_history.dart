import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/nlu_result.dart';
import '../repositories/nlu_repository.dart';

/// Use case for getting command history
class GetCommandHistory {
  final NLURepository repository;

  GetCommandHistory(this.repository);

  Future<Either<Failure, List<NLUResult>>> call({
    required String userId,
    int limit = 50,
  }) {
    return repository.getCommandHistory(
      userId: userId,
      limit: limit,
    );
  }
}
