import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/nlu_result.dart';
import '../repositories/nlu_repository.dart';

/// Use case for processing voice commands
class ProcessVoiceCommand {
  final NLURepository repository;

  ProcessVoiceCommand(this.repository);

  Future<Either<Failure, NLUResult>> call({
    required String audioData,
    required String userId,
    String? sessionId,
  }) {
    return repository.processVoiceCommand(
      audioData: audioData,
      userId: userId,
      sessionId: sessionId,
    );
  }
}
