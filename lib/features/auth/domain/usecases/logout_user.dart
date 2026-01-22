import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/auth_repository.dart';

/// Use case for logging out the current user
class LogoutUser {
  final AuthRepository repository;

  LogoutUser(this.repository);

  Future<Either<Failure, void>> call() async {
    // For logout, we don't need to do anything with the repository
    // The actual session clearing is handled by the state notifier
    // This use case is here for consistency and future extension
    return const Right(null);
  }
}
