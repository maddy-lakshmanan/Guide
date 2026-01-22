import 'package:equatable/equatable.dart';
import '../utils/logger.dart';
import '../error/failures.dart';
import 'package:dartz/dartz.dart';

/// Service for managing daily challenges
class DailyChallengeService {
  final AppLogger _logger = AppLogger();

  // ==================== CHALLENGE GENERATION ====================

  /// Generate daily challenges for user
  Future<Either<Failure, List<DailyChallenge>>> generateDailyChallenges({
    required String userId,
    required int userLevel,
    required List<String> completedLessons,
    DateTime? date,
  }) async {
    try {
      final challengeDate = date ?? DateTime.now();
      _logger.info('Generating daily challenges for $userId on $challengeDate');

      final challenges = <DailyChallenge>[];

      // Challenge 1: Complete lessons
      challenges.add(DailyChallenge(
        id: 'daily_${challengeDate.toIso8601String()}_lessons',
        type: ChallengeType.completeLessons,
        title: 'Complete 3 Lessons',
        description: 'Finish 3 lessons today to earn bonus XP!',
        targetValue: 3,
        currentValue: 0,
        xpReward: 100,
        expiresAt: _getEndOfDay(challengeDate),
        createdAt: challengeDate,
      ));

      // Challenge 2: Maintain streak
      challenges.add(DailyChallenge(
        id: 'daily_${challengeDate.toIso8601String()}_streak',
        type: ChallengeType.maintainStreak,
        title: 'Keep Your Streak',
        description: 'Complete at least one lesson to maintain your streak!',
        targetValue: 1,
        currentValue: 0,
        xpReward: 50,
        expiresAt: _getEndOfDay(challengeDate),
        createdAt: challengeDate,
      ));

      // Challenge 3: High attention score
      challenges.add(DailyChallenge(
        id: 'daily_${challengeDate.toIso8601String()}_attention',
        type: ChallengeType.highAttention,
        title: 'Stay Focused',
        description: 'Maintain 80%+ attention score in 2 lessons',
        targetValue: 2,
        currentValue: 0,
        xpReward: 75,
        expiresAt: _getEndOfDay(challengeDate),
        createdAt: challengeDate,
      ));

      // Challenge 4: Perfect quiz score
      challenges.add(DailyChallenge(
        id: 'daily_${challengeDate.toIso8601String()}_quiz',
        type: ChallengeType.perfectQuiz,
        title: 'Quiz Master',
        description: 'Score 100% on any quiz today',
        targetValue: 1,
        currentValue: 0,
        xpReward: 150,
        expiresAt: _getEndOfDay(challengeDate),
        createdAt: challengeDate,
      ));

      // Challenge 5: Time-based (Learn in morning)
      if (challengeDate.hour < 12) {
        challenges.add(DailyChallenge(
          id: 'daily_${challengeDate.toIso8601String()}_morning',
          type: ChallengeType.timeWindow,
          title: 'Early Bird',
          description: 'Complete a lesson before noon',
          targetValue: 1,
          currentValue: 0,
          xpReward: 50,
          expiresAt: _getEndOfDay(challengeDate),
          createdAt: challengeDate,
          metadata: {'time_window': 'morning'},
        ));
      }

      return Right(challenges);
    } catch (e) {
      _logger.error('Failed to generate challenges: $e');
      return Left(ServerFailure('Failed to generate challenges'));
    }
  }

  /// Get weekly challenges (harder, more XP)
  Future<Either<Failure, List<WeeklyChallenge>>> generateWeeklyChallenges({
    required String userId,
    required int userLevel,
    DateTime? weekStart,
  }) async {
    try {
      final startDate = weekStart ?? _getStartOfWeek(DateTime.now());
      final endDate = startDate.add(const Duration(days: 7));

      _logger.info('Generating weekly challenges for $userId');

      final challenges = <WeeklyChallenge>[
        WeeklyChallenge(
          id: 'weekly_${startDate.toIso8601String()}_lessons',
          type: ChallengeType.completeLessons,
          title: 'Weekly Warrior',
          description: 'Complete 20 lessons this week',
          targetValue: 20,
          currentValue: 0,
          xpReward: 500,
          expiresAt: endDate,
          createdAt: startDate,
        ),
        WeeklyChallenge(
          id: 'weekly_${startDate.toIso8601String()}_subjects',
          type: ChallengeType.multipleSubjects,
          title: 'Well-Rounded Learner',
          description: 'Complete lessons in 5 different subjects',
          targetValue: 5,
          currentValue: 0,
          xpReward: 300,
          expiresAt: endDate,
          createdAt: startDate,
        ),
        WeeklyChallenge(
          id: 'weekly_${startDate.toIso8601String()}_time',
          type: ChallengeType.totalTime,
          title: 'Dedicated Scholar',
          description: 'Spend 5 hours learning this week',
          targetValue: 300, // 5 hours in minutes
          currentValue: 0,
          xpReward: 400,
          expiresAt: endDate,
          createdAt: startDate,
        ),
      ];

      return Right(challenges);
    } catch (e) {
      _logger.error('Failed to generate weekly challenges: $e');
      return Left(ServerFailure('Failed to generate weekly challenges'));
    }
  }

  // ==================== CHALLENGE PROGRESS ====================

  /// Update challenge progress
  Future<Either<Failure, DailyChallenge>> updateChallengeProgress({
    required DailyChallenge challenge,
    required int increment,
  }) async {
    try {
      final newValue = (challenge.currentValue + increment).clamp(0, challenge.targetValue);
      final updated = challenge.copyWith(currentValue: newValue);

      if (updated.isCompleted && !challenge.isCompleted) {
        _logger.info('Challenge completed: ${challenge.title}');
        // Trigger completion notification
        _onChallengeCompleted(updated);
      }

      return Right(updated);
    } catch (e) {
      _logger.error('Failed to update challenge progress: $e');
      return Left(ServerFailure('Failed to update progress'));
    }
  }

  /// Check if action completes any challenges
  Future<List<DailyChallenge>> checkChallengeCompletion({
    required List<DailyChallenge> activeChallenges,
    required String actionType,
    Map<String, dynamic>? actionData,
  }) async {
    final completed = <DailyChallenge>[];

    for (final challenge in activeChallenges) {
      if (challenge.isCompleted) continue;

      bool shouldUpdate = false;
      int increment = 0;

      switch (challenge.type) {
        case ChallengeType.completeLessons:
          if (actionType == 'lesson_complete') {
            shouldUpdate = true;
            increment = 1;
          }
          break;

        case ChallengeType.maintainStreak:
          if (actionType == 'lesson_complete') {
            shouldUpdate = true;
            increment = 1;
          }
          break;

        case ChallengeType.highAttention:
          if (actionType == 'lesson_complete') {
            final attentionScore = actionData?['attention_score'] ?? 0;
            if (attentionScore >= 80) {
              shouldUpdate = true;
              increment = 1;
            }
          }
          break;

        case ChallengeType.perfectQuiz:
          if (actionType == 'quiz_complete') {
            final score = actionData?['score'] ?? 0;
            final total = actionData?['total'] ?? 1;
            if (score == total) {
              shouldUpdate = true;
              increment = 1;
            }
          }
          break;

        case ChallengeType.timeWindow:
          if (actionType == 'lesson_complete') {
            final timeWindow = challenge.metadata?['time_window'] ?? '';
            final hour = DateTime.now().hour;
            if (timeWindow == 'morning' && hour < 12) {
              shouldUpdate = true;
              increment = 1;
            }
          }
          break;

        case ChallengeType.multipleSubjects:
          if (actionType == 'lesson_complete') {
            final subject = actionData?['subject'] ?? '';
            final completedSubjects = actionData?['completed_subjects'] as List? ?? [];
            if (subject.isNotEmpty && !completedSubjects.contains(subject)) {
              shouldUpdate = true;
              increment = 1;
            }
          }
          break;

        case ChallengeType.totalTime:
          if (actionType == 'lesson_complete') {
            final minutes = actionData?['duration_minutes'] ?? 0;
            shouldUpdate = true;
            increment = minutes;
          }
          break;
      }

      if (shouldUpdate) {
        final result = await updateChallengeProgress(
          challenge: challenge,
          increment: increment,
        );
        result.fold(
          (_) {},
          (updated) {
            if (updated.isCompleted) {
              completed.add(updated);
            }
          },
        );
      }
    }

    return completed;
  }

  // ==================== CHALLENGE REWARDS ====================

  /// Claim challenge reward
  Future<Either<Failure, ChallengeReward>> claimReward({
    required String userId,
    required DailyChallenge challenge,
  }) async {
    try {
      if (!challenge.isCompleted) {
        return Left(ValidationFailure('Challenge not completed'));
      }

      if (challenge.rewardClaimed) {
        return Left(ValidationFailure('Reward already claimed'));
      }

      _logger.info('Claiming reward for challenge: ${challenge.id}');

      final reward = ChallengeReward(
        challengeId: challenge.id,
        userId: userId,
        xpAmount: challenge.xpReward,
        claimedAt: DateTime.now(),
      );

      return Right(reward);
    } catch (e) {
      _logger.error('Failed to claim reward: $e');
      return Left(ServerFailure('Failed to claim reward'));
    }
  }

  // ==================== HELPER METHODS ====================

  DateTime _getEndOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59);
  }

  DateTime _getStartOfWeek(DateTime date) {
    final daysFromMonday = date.weekday - 1;
    return DateTime(date.year, date.month, date.day - daysFromMonday);
  }

  void _onChallengeCompleted(DailyChallenge challenge) {
    // Trigger notification or celebration animation
    _logger.info('🎉 Challenge completed: ${challenge.title}');
  }
}

// ==================== ENUMS ====================

/// Types of challenges
enum ChallengeType {
  completeLessons,
  maintainStreak,
  highAttention,
  perfectQuiz,
  timeWindow,
  multipleSubjects,
  totalTime,
  socialShare,
}

// ==================== MODELS ====================

/// Daily challenge model
class DailyChallenge extends Equatable {
  final String id;
  final ChallengeType type;
  final String title;
  final String description;
  final int targetValue;
  final int currentValue;
  final int xpReward;
  final DateTime expiresAt;
  final DateTime createdAt;
  final bool rewardClaimed;
  final Map<String, dynamic>? metadata;

  const DailyChallenge({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.targetValue,
    required this.currentValue,
    required this.xpReward,
    required this.expiresAt,
    required this.createdAt,
    this.rewardClaimed = false,
    this.metadata,
  });

  bool get isCompleted => currentValue >= targetValue;
  bool get isExpired => DateTime.now().isAfter(expiresAt);
  double get progress => (currentValue / targetValue).clamp(0.0, 1.0);

  DailyChallenge copyWith({
    int? currentValue,
    bool? rewardClaimed,
  }) {
    return DailyChallenge(
      id: id,
      type: type,
      title: title,
      description: description,
      targetValue: targetValue,
      currentValue: currentValue ?? this.currentValue,
      xpReward: xpReward,
      expiresAt: expiresAt,
      createdAt: createdAt,
      rewardClaimed: rewardClaimed ?? this.rewardClaimed,
      metadata: metadata,
    );
  }

  @override
  List<Object?> get props => [
        id,
        type,
        title,
        description,
        targetValue,
        currentValue,
        xpReward,
        expiresAt,
        createdAt,
        rewardClaimed,
        metadata,
      ];
}

/// Weekly challenge model
class WeeklyChallenge extends Equatable {
  final String id;
  final ChallengeType type;
  final String title;
  final String description;
  final int targetValue;
  final int currentValue;
  final int xpReward;
  final DateTime expiresAt;
  final DateTime createdAt;
  final bool rewardClaimed;

  const WeeklyChallenge({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.targetValue,
    required this.currentValue,
    required this.xpReward,
    required this.expiresAt,
    required this.createdAt,
    this.rewardClaimed = false,
  });

  bool get isCompleted => currentValue >= targetValue;
  bool get isExpired => DateTime.now().isAfter(expiresAt);
  double get progress => (currentValue / targetValue).clamp(0.0, 1.0);

  @override
  List<Object?> get props => [
        id,
        type,
        title,
        description,
        targetValue,
        currentValue,
        xpReward,
        expiresAt,
        createdAt,
        rewardClaimed,
      ];
}

/// Challenge reward
class ChallengeReward extends Equatable {
  final String challengeId;
  final String userId;
  final int xpAmount;
  final DateTime claimedAt;

  const ChallengeReward({
    required this.challengeId,
    required this.userId,
    required this.xpAmount,
    required this.claimedAt,
  });

  @override
  List<Object?> get props => [challengeId, userId, xpAmount, claimedAt];
}
