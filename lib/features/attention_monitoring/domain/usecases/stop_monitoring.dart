import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/attention_repository.dart';

/// Use case for stopping attention monitoring
/// 
/// This is mainly a placeholder for future cleanup operations
class StopMonitoring {
  final AttentionRepository repository;

  StopMonitoring(this.repository);

  Future<Either<Failure, void>> call() async {
    // No repository operations needed for stopping monitoring
    // The actual stream cancellation is handled by the state notifier
    return const Right(null);
  }
}
