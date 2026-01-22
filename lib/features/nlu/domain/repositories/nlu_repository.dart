import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/nlu_result.dart';

/// Abstract repository for NLU (Natural Language Understanding) operations
/// 
/// This follows the repository pattern from Clean Architecture,
/// defining the contract that data layer implementations must follow.
abstract class NLURepository {
  /// Process voice command and return NLU result
  /// 
  /// Returns [Right(NLUResult)] on success, [Left(Failure)] on error
  Future<Either<Failure, NLUResult>> processVoiceCommand({
    required String audioData,
    required String userId,
    String? sessionId,
  });

  /// Process text input and return NLU result
  /// 
  /// Returns [Right(NLUResult)] on success, [Left(Failure)] on error
  Future<Either<Failure, NLUResult>> processTextInput({
    required String text,
    required String userId,
    String? sessionId,
  });

  /// Save NLU result to history
  /// 
  /// Returns [Right(void)] on success, [Left(Failure)] on error
  Future<Either<Failure, void>> saveNLUResult(NLUResult result);

  /// Get command history for a user
  /// 
  /// Returns [Right(List<NLUResult>)] on success, [Left(Failure)] on error
  Future<Either<Failure, List<NLUResult>>> getCommandHistory({
    required String userId,
    int limit = 50,
  });

  /// Get command history for a session
  /// 
  /// Returns [Right(List<NLUResult>)] on success, [Left(Failure)] on error
  Future<Either<Failure, List<NLUResult>>> getSessionCommandHistory(String sessionId);

  /// Delete command history for a user
  /// 
  /// Returns [Right(int)] (number of records deleted) on success, [Left(Failure)] on error
  Future<Either<Failure, int>> deleteUserCommandHistory(String userId);

  /// Delete command history for a session
  /// 
  /// Returns [Right(int)] (number of records deleted) on success, [Left(Failure)] on error
  Future<Either<Failure, int>> deleteSessionCommandHistory(String sessionId);

  /// Get NLU model information
  /// 
  /// Returns [Right(Map<String, dynamic>)] with model info on success, [Left(Failure)] on error
  /// 
  /// Model info includes:
  /// - modelName: String
  /// - modelVersion: String
  /// - supportedIntents: List<String>
  /// - lastUpdated: DateTime
  Future<Either<Failure, Map<String, dynamic>>> getModelInfo();

  /// Check if NLU model is available and ready
  /// 
  /// Returns [Right(bool)] on success, [Left(Failure)] on error
  Future<Either<Failure, bool>> isModelReady();
}
