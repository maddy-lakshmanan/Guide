import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_profile.dart';

/// Abstract repository for authentication operations
/// 
/// This follows the repository pattern from Clean Architecture,
/// defining the contract that data layer implementations must follow.
abstract class AuthRepository {
  /// Get user profile by user ID
  /// 
  /// Returns [Right(UserProfile)] on success, [Left(Failure)] on error
  Future<Either<Failure, UserProfile>> getUserProfile(String userId);

  /// Get all user profiles
  /// 
  /// Returns [Right(List<UserProfile>)] on success, [Left(Failure)] on error
  Future<Either<Failure, List<UserProfile>>> getAllUserProfiles();

  /// Create a new user profile
  /// 
  /// Returns [Right(UserProfile)] on success, [Left(Failure)] on error
  Future<Either<Failure, UserProfile>> createUserProfile(UserProfile profile);

  /// Update an existing user profile
  /// 
  /// Returns [Right(UserProfile)] on success, [Left(Failure)] on error
  Future<Either<Failure, UserProfile>> updateUserProfile(UserProfile profile);

  /// Delete a user profile by user ID
  /// 
  /// Returns [Right(void)] on success, [Left(Failure)] on error
  Future<Either<Failure, void>> deleteUserProfile(String userId);

  /// Validate user credentials
  /// 
  /// Returns [Right(UserProfile)] on success, [Left(Failure)] on invalid credentials
  Future<Either<Failure, UserProfile>> validateCredentials({
    required String userName,
    required String password,
  });

  /// Check if a user exists by user ID
  /// 
  /// Returns [Right(bool)] on success, [Left(Failure)] on error
  Future<Either<Failure, bool>> userExists(String userId);

  /// Get the last logged in user ID from settings
  /// 
  /// Returns [Right(String?)] on success (null if no last user), [Left(Failure)] on error
  Future<Either<Failure, String?>> getLastLoggedInUser();

  /// Save the last logged in user ID to settings
  /// 
  /// Returns [Right(void)] on success, [Left(Failure)] on error
  Future<Either<Failure, void>> saveLastLoggedInUser(String userId);
}
