import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_profile.dart';
import '../repositories/auth_repository.dart';

/// Use case for logging in a user
/// 
/// Validates credentials and returns user profile on success
class LoginUser {
  final AuthRepository repository;

  LoginUser(this.repository);

  Future<Either<Failure, UserProfile>> call({
    required String userName,
    required String password,
  }) async {
    // Validate credentials
    final result = await repository.validateCredentials(
      userName: userName,
      password: password,
    );

    // If successful, save as last logged in user
    return result.fold(
      (failure) => Left(failure),
      (profile) async {
        await repository.saveLastLoggedInUser(profile.userId);
        return Right(profile);
      },
    );
  }
}
