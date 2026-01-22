import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_profile.dart';
import '../repositories/auth_repository.dart';

/// Use case for getting all user profiles
/// 
/// Useful for multi-user selection screens
class GetAllUserProfiles {
  final AuthRepository repository;

  GetAllUserProfiles(this.repository);

  Future<Either<Failure, List<UserProfile>>> call() {
    return repository.getAllUserProfiles();
  }
}
