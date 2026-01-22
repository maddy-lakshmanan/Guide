import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/nlu_result.dart';
import '../repositories/nlu_repository.dart';

/// Use case for processing text input
class ProcessTextInput {
  final NLURepository repository;

  ProcessTextInput(this.repository);

  Future<Either<Failure, NLUResult>> call({
    required String text,
    required String userId,
    String? sessionId,
  }) {
    return repository.processTextInput(
      text: text,
      userId: userId,
      sessionId: sessionId,
    );
  }
}
