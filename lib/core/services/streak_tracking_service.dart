import 'package:equatable/equatable.dart';
import '../utils/logger.dart';
import '../error/failures.dart';
import 'package:dartz/dartz.dart';

/// Enhanced service for tracking learning streaks
class StreakTrackingService {
  final AppLogger _logger = AppLogger();

  // Streak settings
  static const int milestoneThresholds = 7; // Weekly milestones
  static const int freezeMaxCount = 3; // Max streak freezes per month
  static const int recoveryWindowHours = 24; // Hours to recover missed streak

  // ==================== STREAK MANAGEMENT ====================

  /// Check in for today (mark learning activity)
  Future<Either<Failure, StreakStatus>> checkIn({
    required String userId,
    required StreakData currentStreak,
  }) async {
    try {
      final now = DateTime.now();
      final today = _getDateOnly(now);
      final lastCheckIn = _getDateOnly(currentStreak.lastCheckInDate);

      // Already checked in today
      if (today == lastCheckIn) {
        return Right(StreakStatus(
          streakData: currentStreak,
          isNewCheckIn: false,
          message: 'Already checked in today!',
        ));
      }

      // Check if streak continues
      final daysSinceLastCheckIn = today.difference(lastCheckIn).inDays;

      StreakData updatedStreak;

      if (daysSinceLastCheckIn == 1) {
        // Perfect! Streak continues
        updatedStreak = currentStreak.copyWith(
          currentStreak: currentStreak.currentStreak + 1,
          lastCheckInDate: now,
          totalCheckIns: currentStreak.totalCheckIns + 1,
          longestStreak: _max(
            currentStreak.longestStreak,
            currentStreak.currentStreak + 1,
          ),
        );

        _logger.info('Streak continued: ${updatedStreak.currentStreak} days');
      } else if (daysSinceLastCheckIn > 1) {
        // Streak broken
        final wasFrozen = await _checkAndApplyFreeze(currentStreak);

        if (wasFrozen) {
          // Streak saved by freeze!
          updatedStreak = currentStreak.copyWith(
            currentStreak: currentStreak.currentStreak + 1,
            lastCheckInDate: now,
            totalCheckIns: currentStreak.totalCheckIns + 1,
            freezesUsed: currentStreak.freezesUsed + 1,
          );
          _logger.info('Streak saved by freeze!');
        } else {
          // Streak lost
          updatedStreak = currentStreak.copyWith(
            currentStreak: 1,
            lastCheckInDate: now,
            totalCheckIns: currentStreak.totalCheckIns + 1,
            lastStreakBrokenDate: now,
          );
          _logger.info('Streak broken. Starting fresh.');
        }
      } else {
        updatedStreak = currentStreak;
      }

      // Check for milestones
      final milestone = _checkMilestone(updatedStreak.currentStreak);

      return Right(StreakStatus(
        streakData: updatedStreak,
        isNewCheckIn: true,
        message: _getCheckInMessage(updatedStreak.currentStreak),
        milestoneReached: milestone,
      ));
    } catch (e) {
      _logger.error('Failed to check in: $e');
      return Left(ServerFailure('Failed to check in'));
    }
  }

  /// Freeze streak (use when user can't learn)
  Future<Either<Failure, StreakData>> freezeStreak({
    required String userId,
    required StreakData currentStreak,
  }) async {
    try {
      if (currentStreak.freezesAvailable <= 0) {
        return Left(ValidationFailure('No streak freezes available'));
      }

      final now = DateTime.now();
      final updated = currentStreak.copyWith(
        freezeActive: true,
        freezeActivatedAt: now,
        freezesAvailable: currentStreak.freezesAvailable - 1,
      );

      _logger.info('Streak frozen for 24 hours');
      return Right(updated);
    } catch (e) {
      _logger.error('Failed to freeze streak: $e');
      return Left(ServerFailure('Failed to freeze streak'));
    }
  }

  /// Recover broken streak (within 24 hours)
  Future<Either<Failure, StreakData>> recoverStreak({
    required String userId,
    required StreakData currentStreak,
    required int xpCost,
  }) async {
    try {
      if (currentStreak.lastStreakBrokenDate == null) {
        return Left(ValidationFailure('No broken streak to recover'));
      }

      final hoursSinceBroken = DateTime.now()
          .difference(currentStreak.lastStreakBrokenDate!)
          .inHours;

      if (hoursSinceBroken > recoveryWindowHours) {
        return Left(ValidationFailure('Recovery window expired'));
      }

      // Recover to previous streak
      final recovered = currentStreak.copyWith(
        currentStreak: currentStreak.longestStreak,
        lastStreakBrokenDate: null,
      );

      _logger.info('Streak recovered to ${recovered.currentStreak} days');
      return Right(recovered);
    } catch (e) {
      _logger.error('Failed to recover streak: $e');
      return Left(ServerFailure('Failed to recover streak'));
    }
  }

  // ==================== STREAK STATISTICS ====================

  /// Get streak statistics
  StreakStatistics getStatistics(StreakData streak) {
    final milestones = _getAllMilestones(streak.longestStreak);
    final nextMilestone = _getNextMilestone(streak.currentStreak);
    final daysUntilNextMilestone = nextMilestone - streak.currentStreak;

    return StreakStatistics(
      currentStreak: streak.currentStreak,
      longestStreak: streak.longestStreak,
      totalCheckIns: streak.totalCheckIns,
      milestonesReached: milestones.length,
      nextMilestone: nextMilestone,
      daysUntilNextMilestone: daysUntilNextMilestone,
      freezesAvailable: streak.freezesAvailable,
      freezesUsed: streak.freezesUsed,
      consistency: _calculateConsistency(streak),
    );
  }

  /// Calculate consistency percentage
  double _calculateConsistency(StreakData streak) {
    if (streak.totalCheckIns == 0) return 0.0;

    final accountAge = DateTime.now()
        .difference(streak.accountCreatedDate)
        .inDays;

    if (accountAge == 0) return 100.0;

    return (streak.totalCheckIns / accountAge * 100).clamp(0.0, 100.0);
  }

  // ==================== MILESTONE REWARDS ====================

  /// Get reward for milestone
  StreakMilestoneReward? getMilestoneReward(int streakDays) {
    final milestone = _checkMilestone(streakDays);
    if (milestone == null) return null;

    return StreakMilestoneReward(
      milestone: milestone,
      xpReward: _calculateMilestoneXP(milestone),
      badgeId: 'streak_${milestone}_days',
      title: _getMilestoneTitle(milestone),
      description: 'Maintained a $milestone day learning streak!',
    );
  }

  int _calculateMilestoneXP(int milestone) {
    if (milestone >= 100) return 1000;
    if (milestone >= 30) return 500;
    if (milestone >= 14) return 250;
    if (milestone >= 7) return 100;
    return 50;
  }

  String _getMilestoneTitle(int milestone) {
    if (milestone >= 100) return 'Century Streak!';
    if (milestone >= 30) return 'Month Master!';
    if (milestone >= 14) return 'Two Week Warrior!';
    if (milestone >= 7) return 'Week Champion!';
    return 'Streak Started!';
  }

  // ==================== HELPER METHODS ====================

  DateTime _getDateOnly(DateTime dateTime) {
    return DateTime(dateTime.year, dateTime.month, dateTime.day);
  }

  int _max(int a, int b) => a > b ? a : b;

  Future<bool> _checkAndApplyFreeze(StreakData streak) async {
    if (streak.freezeActive && streak.freezeActivatedAt != null) {
      final hoursSinceFreeze =
          DateTime.now().difference(streak.freezeActivatedAt!).inHours;

      if (hoursSinceFreeze <= 24) {
        return true; // Freeze still active
      }
    }

    return false;
  }

  int? _checkMilestone(int streakDays) {
    final milestones = [3, 7, 14, 30, 50, 100, 365];
    if (milestones.contains(streakDays)) {
      return streakDays;
    }
    return null;
  }

  List<int> _getAllMilestones(int maxStreak) {
    final milestones = [3, 7, 14, 30, 50, 100, 365];
    return milestones.where((m) => m <= maxStreak).toList();
  }

  int _getNextMilestone(int currentStreak) {
    final milestones = [3, 7, 14, 30, 50, 100, 365];
    for (final milestone in milestones) {
      if (milestone > currentStreak) {
        return milestone;
      }
    }
    return 365;
  }

  String _getCheckInMessage(int streakDays) {
    if (streakDays >= 100) return '🔥 Century streak! You\'re unstoppable!';
    if (streakDays >= 30) return '🎉 30 day streak! Amazing dedication!';
    if (streakDays >= 7) return '⭐ Week streak! Keep it up!';
    if (streakDays >= 3) return '✨ 3 day streak! You\'re on a roll!';
    return '🎯 Great start! Keep going!';
  }
}

// ==================== MODELS ====================

/// Streak data model
class StreakData extends Equatable {
  final String userId;
  final int currentStreak;
  final int longestStreak;
  final DateTime lastCheckInDate;
  final DateTime? lastStreakBrokenDate;
  final int totalCheckIns;
  final DateTime accountCreatedDate;
  final int freezesAvailable;
  final int freezesUsed;
  final bool freezeActive;
  final DateTime? freezeActivatedAt;

  const StreakData({
    required this.userId,
    required this.currentStreak,
    required this.longestStreak,
    required this.lastCheckInDate,
    this.lastStreakBrokenDate,
    required this.totalCheckIns,
    required this.accountCreatedDate,
    this.freezesAvailable = 3,
    this.freezesUsed = 0,
    this.freezeActive = false,
    this.freezeActivatedAt,
  });

  StreakData copyWith({
    int? currentStreak,
    int? longestStreak,
    DateTime? lastCheckInDate,
    DateTime? lastStreakBrokenDate,
    int? totalCheckIns,
    int? freezesAvailable,
    int? freezesUsed,
    bool? freezeActive,
    DateTime? freezeActivatedAt,
  }) {
    return StreakData(
      userId: userId,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastCheckInDate: lastCheckInDate ?? this.lastCheckInDate,
      lastStreakBrokenDate: lastStreakBrokenDate ?? this.lastStreakBrokenDate,
      totalCheckIns: totalCheckIns ?? this.totalCheckIns,
      accountCreatedDate: accountCreatedDate,
      freezesAvailable: freezesAvailable ?? this.freezesAvailable,
      freezesUsed: freezesUsed ?? this.freezesUsed,
      freezeActive: freezeActive ?? this.freezeActive,
      freezeActivatedAt: freezeActivatedAt ?? this.freezeActivatedAt,
    );
  }

  @override
  List<Object?> get props => [
        userId,
        currentStreak,
        longestStreak,
        lastCheckInDate,
        lastStreakBrokenDate,
        totalCheckIns,
        accountCreatedDate,
        freezesAvailable,
        freezesUsed,
        freezeActive,
        freezeActivatedAt,
      ];
}

/// Streak status after check-in
class StreakStatus extends Equatable {
  final StreakData streakData;
  final bool isNewCheckIn;
  final String message;
  final int? milestoneReached;

  const StreakStatus({
    required this.streakData,
    required this.isNewCheckIn,
    required this.message,
    this.milestoneReached,
  });

  @override
  List<Object?> get props => [
        streakData,
        isNewCheckIn,
        message,
        milestoneReached,
      ];
}

/// Streak statistics
class StreakStatistics extends Equatable {
  final int currentStreak;
  final int longestStreak;
  final int totalCheckIns;
  final int milestonesReached;
  final int nextMilestone;
  final int daysUntilNextMilestone;
  final int freezesAvailable;
  final int freezesUsed;
  final double consistency;

  const StreakStatistics({
    required this.currentStreak,
    required this.longestStreak,
    required this.totalCheckIns,
    required this.milestonesReached,
    required this.nextMilestone,
    required this.daysUntilNextMilestone,
    required this.freezesAvailable,
    required this.freezesUsed,
    required this.consistency,
  });

  @override
  List<Object?> get props => [
        currentStreak,
        longestStreak,
        totalCheckIns,
        milestonesReached,
        nextMilestone,
        daysUntilNextMilestone,
        freezesAvailable,
        freezesUsed,
        consistency,
      ];
}

/// Streak milestone reward
class StreakMilestoneReward extends Equatable {
  final int milestone;
  final int xpReward;
  final String badgeId;
  final String title;
  final String description;

  const StreakMilestoneReward({
    required this.milestone,
    required this.xpReward,
    required this.badgeId,
    required this.title,
    required this.description,
  });

  @override
  List<Object?> get props => [
        milestone,
        xpReward,
        badgeId,
        title,
        description,
      ];
}
