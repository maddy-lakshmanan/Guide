import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_profile.dart';
import '../repositories/auth_repository.dart';

/// Use case for switching between user profiles
/// 
/// This is useful for multi-user scenarios (e.g., multiple children)
class SwitchUser {
  final AuthRepository repository;

  SwitchUser(this.repository);

  Future<Either<Failure, UserProfile>> call(String userId) async {
    // Get the user profile
    final result = await repository.getUserProfile(userId);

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
