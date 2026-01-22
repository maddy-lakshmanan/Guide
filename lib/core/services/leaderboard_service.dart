import 'package:equatable/equatable.dart';
import '../utils/logger.dart';
import '../error/failures.dart';
import 'package:dartz/dartz.dart';
import '../../features/auth/data/datasources/firebase_auth_datasource.dart';
import '../../features/learning/data/datasources/firestore_datasource.dart';

/// Service for managing leaderboards
class LeaderboardService {
  final FirestoreDataSource _firestore;
  final AppLogger _logger = AppLogger();

  LeaderboardService({
    FirestoreDataSource? firestore,
  }) : _firestore = firestore ?? FirestoreDataSource();

  // ==================== LEADERBOARD FETCHING ====================

  /// Get global leaderboard
  Future<Either<Failure, List<LeaderboardEntry>>> getGlobalLeaderboard({
    LeaderboardType type = LeaderboardType.xp,
    TimeFilter timeFilter = TimeFilter.allTime,
    int limit = 100,
  }) async {
    try {
      _logger.info('Fetching global leaderboard: $type, $timeFilter');

      // In a real implementation, this would query Firestore
      // with appropriate filters and ordering
      final entries = await _fetchLeaderboardEntries(
        scope: LeaderboardScope.global,
        type: type,
        timeFilter: timeFilter,
        limit: limit,
      );

      return Right(entries);
    } catch (e) {
      _logger.error('Failed to fetch global leaderboard: $e');
      return Left(ServerFailure('Failed to fetch leaderboard'));
    }
  }

  /// Get friend leaderboard
  Future<Either<Failure, List<LeaderboardEntry>>> getFriendLeaderboard({
    required String userId,
    LeaderboardType type = LeaderboardType.xp,
    TimeFilter timeFilter = TimeFilter.allTime,
  }) async {
    try {
      _logger.info('Fetching friend leaderboard for user: $userId');

      // Get user's friends list
      final friends = await _getUserFriends(userId);

      // Fetch leaderboard for friends
      final entries = await _fetchLeaderboardEntries(
        scope: LeaderboardScope.friends,
        type: type,
        timeFilter: timeFilter,
        userIds: [userId, ...friends],
      );

      return Right(entries);
    } catch (e) {
      _logger.error('Failed to fetch friend leaderboard: $e');
      return Left(ServerFailure('Failed to fetch friend leaderboard'));
    }
  }

  /// Get class leaderboard
  Future<Either<Failure, List<LeaderboardEntry>>> getClassLeaderboard({
    required String classId,
    LeaderboardType type = LeaderboardType.xp,
    TimeFilter timeFilter = TimeFilter.allTime,
  }) async {
    try {
      _logger.info('Fetching class leaderboard: $classId');

      final entries = await _fetchLeaderboardEntries(
        scope: LeaderboardScope.class_,
        type: type,
        timeFilter: timeFilter,
        classId: classId,
      );

      return Right(entries);
    } catch (e) {
      _logger.error('Failed to fetch class leaderboard: $e');
      return Left(ServerFailure('Failed to fetch class leaderboard'));
    }
  }

  /// Get grade-level leaderboard
  Future<Either<Failure, List<LeaderboardEntry>>> getGradeLevelLeaderboard({
    required int gradeLevel,
    LeaderboardType type = LeaderboardType.xp,
    TimeFilter timeFilter = TimeFilter.allTime,
    int limit = 100,
  }) async {
    try {
      _logger.info('Fetching grade-level leaderboard: Grade $gradeLevel');

      final entries = await _fetchLeaderboardEntries(
        scope: LeaderboardScope.grade,
        type: type,
        timeFilter: timeFilter,
        gradeLevel: gradeLevel,
        limit: limit,
      );

      return Right(entries);
    } catch (e) {
      _logger.error('Failed to fetch grade-level leaderboard: $e');
      return Left(ServerFailure('Failed to fetch grade-level leaderboard'));
    }
  }

  // ==================== USER RANKING ====================

  /// Get user's rank in leaderboard
  Future<Either<Failure, UserRanking>> getUserRanking({
    required String userId,
    LeaderboardScope scope = LeaderboardScope.global,
    LeaderboardType type = LeaderboardType.xp,
    TimeFilter timeFilter = TimeFilter.allTime,
    String? scopeId,
  }) async {
    try {
      _logger.info('Fetching user ranking: $userId');

      // Get user's score
      final userScore = await _getUserScore(userId, type, timeFilter);

      // Calculate rank
      final rank = await _calculateUserRank(
        userId: userId,
        score: userScore,
        scope: scope,
        type: type,
        timeFilter: timeFilter,
        scopeId: scopeId,
      );

      // Get total participants
      final totalUsers = await _getTotalUsers(scope, scopeId);

      return Right(UserRanking(
        userId: userId,
        rank: rank,
        score: userScore,
        totalUsers: totalUsers,
        percentile: _calculatePercentile(rank, totalUsers),
        type: type,
        scope: scope,
        timeFilter: timeFilter,
      ));
    } catch (e) {
      _logger.error('Failed to fetch user ranking: $e');
      return Left(ServerFailure('Failed to fetch user ranking'));
    }
  }

  /// Get users around the current user
  Future<Either<Failure, List<LeaderboardEntry>>> getUsersAround({
    required String userId,
    LeaderboardScope scope = LeaderboardScope.global,
    LeaderboardType type = LeaderboardType.xp,
    int range = 5,
  }) async {
    try {
      _logger.info('Fetching users around: $userId (range: $range)');

      // Get user's rank
      final rankingResult = await getUserRanking(
        userId: userId,
        scope: scope,
        type: type,
      );

      return rankingResult.fold(
        (failure) => Left(failure),
        (ranking) async {
          final startRank = (ranking.rank - range).clamp(1, ranking.rank);
          final endRank = ranking.rank + range;

          final entries = await _fetchLeaderboardEntriesInRange(
            scope: scope,
            type: type,
            startRank: startRank,
            endRank: endRank,
          );

          return Right(entries);
        },
      );
    } catch (e) {
      _logger.error('Failed to fetch users around: $e');
      return Left(ServerFailure('Failed to fetch nearby users'));
    }
  }

  // ==================== SCORE UPDATES ====================

  /// Update user's leaderboard score
  Future<Either<Failure, void>> updateScore({
    required String userId,
    required LeaderboardType type,
    required int score,
  }) async {
    try {
      _logger.info('Updating score for user $userId: $score ($type)');

      // Update in Firestore
      await _firestore.updateUserProfile(userId, {
        'leaderboard_${type.name}': score,
        'leaderboard_updated_at': DateTime.now().toIso8601String(),
      });

      return const Right(null);
    } catch (e) {
      _logger.error('Failed to update score: $e');
      return Left(ServerFailure('Failed to update score'));
    }
  }

  /// Increment user's leaderboard score
  Future<Either<Failure, void>> incrementScore({
    required String userId,
    required LeaderboardType type,
    required int amount,
  }) async {
    try {
      _logger.info('Incrementing score for user $userId: +$amount ($type)');

      // Get current score
      final currentScore = await _getUserScore(userId, type, TimeFilter.allTime);

      // Update with new score
      return await updateScore(
        userId: userId,
        type: type,
        score: currentScore + amount,
      );
    } catch (e) {
      _logger.error('Failed to increment score: $e');
      return Left(ServerFailure('Failed to increment score'));
    }
  }

  // ==================== HELPER METHODS ====================

  Future<List<LeaderboardEntry>> _fetchLeaderboardEntries({
    required LeaderboardScope scope,
    required LeaderboardType type,
    required TimeFilter timeFilter,
    List<String>? userIds,
    String? classId,
    int? gradeLevel,
    int limit = 100,
  }) async {
    // In a real implementation, this would query Firestore
    // For now, return mock data
    return [];
  }

  Future<List<LeaderboardEntry>> _fetchLeaderboardEntriesInRange({
    required LeaderboardScope scope,
    required LeaderboardType type,
    required int startRank,
    required int endRank,
  }) async {
    // In a real implementation, this would query Firestore
    return [];
  }

  Future<int> _getUserScore(
    String userId,
    LeaderboardType type,
    TimeFilter timeFilter,
  ) async {
    // In a real implementation, this would query Firestore
    return 0;
  }

  Future<int> _calculateUserRank({
    required String userId,
    required int score,
    required LeaderboardScope scope,
    required LeaderboardType type,
    required TimeFilter timeFilter,
    String? scopeId,
  }) async {
    // In a real implementation, this would count users with higher scores
    return 1;
  }

  Future<int> _getTotalUsers(LeaderboardScope scope, String? scopeId) async {
    // In a real implementation, this would count total users in scope
    return 0;
  }

  Future<List<String>> _getUserFriends(String userId) async {
    // In a real implementation, this would fetch user's friends
    return [];
  }

  double _calculatePercentile(int rank, int totalUsers) {
    if (totalUsers == 0) return 0.0;
    return ((totalUsers - rank) / totalUsers) * 100;
  }
}

// ==================== ENUMS ====================

/// Leaderboard scope
enum LeaderboardScope {
  global,
  friends,
  class_,
  grade,
  school,
}

/// Leaderboard type (what metric to rank by)
enum LeaderboardType {
  xp,
  lessonsCompleted,
  streakDays,
  attentionScore,
  quizAccuracy,
  timeSpent,
}

/// Time filter for leaderboard
enum TimeFilter {
  daily,
  weekly,
  monthly,
  allTime,
}

// ==================== MODELS ====================

/// Leaderboard entry
class LeaderboardEntry extends Equatable {
  final int rank;
  final String userId;
  final String userName;
  final String? avatarUrl;
  final int score;
  final int level;
  final DateTime lastActive;

  const LeaderboardEntry({
    required this.rank,
    required this.userId,
    required this.userName,
    this.avatarUrl,
    required this.score,
    required this.level,
    required this.lastActive,
  });

  @override
  List<Object?> get props => [
        rank,
        userId,
        userName,
        avatarUrl,
        score,
        level,
        lastActive,
      ];
}

/// User ranking information
class UserRanking extends Equatable {
  final String userId;
  final int rank;
  final int score;
  final int totalUsers;
  final double percentile;
  final LeaderboardType type;
  final LeaderboardScope scope;
  final TimeFilter timeFilter;

  const UserRanking({
    required this.userId,
    required this.rank,
    required this.score,
    required this.totalUsers,
    required this.percentile,
    required this.type,
    required this.scope,
    required this.timeFilter,
  });

  String get percentileFormatted => '${percentile.toStringAsFixed(1)}%';

  bool get isTopTen => rank <= 10;
  bool get isTopHundred => rank <= 100;

  @override
  List<Object?> get props => [
        userId,
        rank,
        score,
        totalUsers,
        percentile,
        type,
        scope,
        timeFilter,
      ];
}
