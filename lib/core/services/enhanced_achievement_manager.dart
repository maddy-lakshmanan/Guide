import 'package:equatable/equatable.dart';
import '../utils/logger.dart';
import '../../features/learning/domain/entities/achievement.dart';

/// Enhanced achievement manager with unlock logic and notifications
class EnhancedAchievementManager {
  final AppLogger _logger = AppLogger();

  // ==================== ACHIEVEMENT CHECKING ====================

  /// Check if conditions are met for achievement unlock
  bool checkUnlockConditions(
    Achievement achievement,
    UserProgress progress,
  ) {
    switch (achievement.category) {
      case 'lessons':
        return _checkLessonAchievements(achievement, progress);
      case 'streak':
        return _checkStreakAchievements(achievement, progress);
      case 'attention':
        return _checkAttentionAchievements(achievement, progress);
      case 'quiz':
        return _checkQuizAchievements(achievement, progress);
      case 'time':
        return _checkTimeAchievements(achievement, progress);
      case 'special':
        return _checkSpecialAchievements(achievement, progress);
      default:
        return false;
    }
  }

  /// Check multiple achievements and return unlocked ones
  List<Achievement> checkAchievements(
    List<Achievement> achievements,
    UserProgress progress,
  ) {
    final unlocked = <Achievement>[];

    for (final achievement in achievements) {
      if (!progress.unlockedAchievements.contains(achievement.id)) {
        if (checkUnlockConditions(achievement, progress)) {
          unlocked.add(achievement);
          _logger.info('Achievement unlocked: ${achievement.name}');
        }
      }
    }

    return unlocked;
  }

  // ==================== CATEGORY-SPECIFIC CHECKS ====================

  bool _checkLessonAchievements(Achievement achievement, UserProgress progress) {
    switch (achievement.id) {
      case 'first_lesson':
        return progress.completedLessons >= 1;
      case 'lesson_master_10':
        return progress.completedLessons >= 10;
      case 'lesson_master_50':
        return progress.completedLessons >= 50;
      case 'lesson_master_100':
        return progress.completedLessons >= 100;
      case 'perfect_score_5':
        return progress.perfectScores >= 5;
      case 'perfect_score_20':
        return progress.perfectScores >= 20;
      case 'subject_expert_math':
        return progress.completedLessonsBySubject['math'] ?? 0 >= 25;
      case 'subject_expert_science':
        return progress.completedLessonsBySubject['science'] ?? 0 >= 25;
      case 'subject_expert_language':
        return progress.completedLessonsBySubject['language'] ?? 0 >= 25;
      default:
        return false;
    }
  }

  bool _checkStreakAchievements(Achievement achievement, UserProgress progress) {
    switch (achievement.id) {
      case 'streak_3':
        return progress.currentStreak >= 3;
      case 'streak_7':
        return progress.currentStreak >= 7;
      case 'streak_30':
        return progress.currentStreak >= 30;
      case 'streak_100':
        return progress.currentStreak >= 100;
      case 'comeback_kid':
        return progress.longestStreak > progress.currentStreak &&
            progress.currentStreak >= 3;
      default:
        return false;
    }
  }

  bool _checkAttentionAchievements(Achievement achievement, UserProgress progress) {
    switch (achievement.id) {
      case 'focused_learner':
        return progress.averageAttentionScore >= 80;
      case 'super_focused':
        return progress.averageAttentionScore >= 95;
      case 'attention_master':
        return progress.averageAttentionScore >= 90 &&
            progress.totalLearningMinutes >= 600;
      default:
        return false;
    }
  }

  bool _checkQuizAchievements(Achievement achievement, UserProgress progress) {
    switch (achievement.id) {
      case 'quiz_whiz':
        return progress.completedQuizzes >= 10;
      case 'quiz_master':
        return progress.completedQuizzes >= 50;
      case 'first_try_pro':
        return progress.firstAttemptSuccesses >= 10;
      case 'speed_demon':
        return progress.fastCompletions >= 20;
      default:
        return false;
    }
  }

  bool _checkTimeAchievements(Achievement achievement, UserProgress progress) {
    switch (achievement.id) {
      case 'hour_power':
        return progress.totalLearningMinutes >= 60;
      case 'ten_hour_scholar':
        return progress.totalLearningMinutes >= 600;
      case 'hundred_hour_hero':
        return progress.totalLearningMinutes >= 6000;
      case 'early_bird':
        return progress.morningLearningCount >= 10;
      case 'night_owl':
        return progress.eveningLearningCount >= 10;
      default:
        return false;
    }
  }

  bool _checkSpecialAchievements(Achievement achievement, UserProgress progress) {
    switch (achievement.id) {
      case 'completion_champion':
        return progress.courseCompletions >= 1;
      case 'all_rounder':
        return progress.completedLessonsBySubject.length >= 5 &&
            progress.completedLessonsBySubject.values.every((count) => count >= 5);
      case 'level_10':
        return progress.level >= 10;
      case 'level_50':
        return progress.level >= 50;
      case 'xp_millionaire':
        return progress.totalXP >= 1000000;
      default:
        return false;
    }
  }

  // ==================== ACHIEVEMENT PROGRESS ====================

  /// Get progress towards achievement unlock (0.0 - 1.0)
  double getAchievementProgress(
    Achievement achievement,
    UserProgress progress,
  ) {
    switch (achievement.category) {
      case 'lessons':
        return _getLessonProgress(achievement, progress);
      case 'streak':
        return _getStreakProgress(achievement, progress);
      case 'attention':
        return _getAttentionProgress(achievement, progress);
      case 'quiz':
        return _getQuizProgress(achievement, progress);
      case 'time':
        return _getTimeProgress(achievement, progress);
      default:
        return 0.0;
    }
  }

  double _getLessonProgress(Achievement achievement, UserProgress progress) {
    switch (achievement.id) {
      case 'lesson_master_10':
        return (progress.completedLessons / 10).clamp(0.0, 1.0);
      case 'lesson_master_50':
        return (progress.completedLessons / 50).clamp(0.0, 1.0);
      case 'lesson_master_100':
        return (progress.completedLessons / 100).clamp(0.0, 1.0);
      case 'perfect_score_5':
        return (progress.perfectScores / 5).clamp(0.0, 1.0);
      case 'perfect_score_20':
        return (progress.perfectScores / 20).clamp(0.0, 1.0);
      default:
        return 0.0;
    }
  }

  double _getStreakProgress(Achievement achievement, UserProgress progress) {
    switch (achievement.id) {
      case 'streak_3':
        return (progress.currentStreak / 3).clamp(0.0, 1.0);
      case 'streak_7':
        return (progress.currentStreak / 7).clamp(0.0, 1.0);
      case 'streak_30':
        return (progress.currentStreak / 30).clamp(0.0, 1.0);
      case 'streak_100':
        return (progress.currentStreak / 100).clamp(0.0, 1.0);
      default:
        return 0.0;
    }
  }

  double _getAttentionProgress(Achievement achievement, UserProgress progress) {
    switch (achievement.id) {
      case 'focused_learner':
        return (progress.averageAttentionScore / 80).clamp(0.0, 1.0);
      case 'super_focused':
        return (progress.averageAttentionScore / 95).clamp(0.0, 1.0);
      default:
        return 0.0;
    }
  }

  double _getQuizProgress(Achievement achievement, UserProgress progress) {
    switch (achievement.id) {
      case 'quiz_whiz':
        return (progress.completedQuizzes / 10).clamp(0.0, 1.0);
      case 'quiz_master':
        return (progress.completedQuizzes / 50).clamp(0.0, 1.0);
      case 'first_try_pro':
        return (progress.firstAttemptSuccesses / 10).clamp(0.0, 1.0);
      case 'speed_demon':
        return (progress.fastCompletions / 20).clamp(0.0, 1.0);
      default:
        return 0.0;
    }
  }

  double _getTimeProgress(Achievement achievement, UserProgress progress) {
    switch (achievement.id) {
      case 'hour_power':
        return (progress.totalLearningMinutes / 60).clamp(0.0, 1.0);
      case 'ten_hour_scholar':
        return (progress.totalLearningMinutes / 600).clamp(0.0, 1.0);
      case 'hundred_hour_hero':
        return (progress.totalLearningMinutes / 6000).clamp(0.0, 1.0);
      default:
        return 0.0;
    }
  }

  // ==================== ACHIEVEMENT NOTIFICATIONS ====================

  /// Create notification for unlocked achievement
  AchievementNotification createNotification(Achievement achievement) {
    return AchievementNotification(
      achievement: achievement,
      timestamp: DateTime.now(),
      message: 'Congratulations! You\'ve unlocked "${achievement.name}"',
    );
  }

  /// Get tier-based reward multiplier
  double getTierMultiplier(String tier) {
    switch (tier.toLowerCase()) {
      case 'bronze':
        return 1.0;
      case 'silver':
        return 1.5;
      case 'gold':
        return 2.0;
      case 'platinum':
        return 2.5;
      case 'diamond':
        return 3.0;
      default:
        return 1.0;
    }
  }

  // ==================== ACHIEVEMENT RECOMMENDATIONS ====================

  /// Get recommended achievements to work towards
  List<AchievementRecommendation> getRecommendations(
    List<Achievement> allAchievements,
    UserProgress progress,
  ) {
    final recommendations = <AchievementRecommendation>[];

    for (final achievement in allAchievements) {
      // Skip already unlocked achievements
      if (progress.unlockedAchievements.contains(achievement.id)) {
        continue;
      }

      final progressValue = getAchievementProgress(achievement, progress);

      // Recommend achievements that are 25-75% complete
      if (progressValue >= 0.25 && progressValue < 1.0) {
        recommendations.add(AchievementRecommendation(
          achievement: achievement,
          progress: progressValue,
          priority: _calculatePriority(progressValue),
        ));
      }
    }

    // Sort by priority (highest first)
    recommendations.sort((a, b) => b.priority.compareTo(a.priority));

    return recommendations.take(5).toList();
  }

  int _calculatePriority(double progress) {
    // Achievements closer to completion get higher priority
    if (progress >= 0.75) return 3; // High priority
    if (progress >= 0.50) return 2; // Medium priority
    return 1; // Low priority
  }
}

// ==================== MODELS ====================

/// User progress data for achievement checking
class UserProgress extends Equatable {
  final int completedLessons;
  final int completedQuizzes;
  final int perfectScores;
  final int currentStreak;
  final int longestStreak;
  final int totalLearningMinutes;
  final double averageAttentionScore;
  final int firstAttemptSuccesses;
  final int fastCompletions;
  final int morningLearningCount;
  final int eveningLearningCount;
  final int courseCompletions;
  final Map<String, int> completedLessonsBySubject;
  final List<String> unlockedAchievements;
  final int level;
  final int totalXP;

  const UserProgress({
    required this.completedLessons,
    required this.completedQuizzes,
    required this.perfectScores,
    required this.currentStreak,
    required this.longestStreak,
    required this.totalLearningMinutes,
    required this.averageAttentionScore,
    required this.firstAttemptSuccesses,
    required this.fastCompletions,
    required this.morningLearningCount,
    required this.eveningLearningCount,
    required this.courseCompletions,
    required this.completedLessonsBySubject,
    required this.unlockedAchievements,
    required this.level,
    required this.totalXP,
  });

  @override
  List<Object?> get props => [
        completedLessons,
        completedQuizzes,
        perfectScores,
        currentStreak,
        longestStreak,
        totalLearningMinutes,
        averageAttentionScore,
        firstAttemptSuccesses,
        fastCompletions,
        morningLearningCount,
        eveningLearningCount,
        courseCompletions,
        completedLessonsBySubject,
        unlockedAchievements,
        level,
        totalXP,
      ];
}

/// Achievement notification
class AchievementNotification extends Equatable {
  final Achievement achievement;
  final DateTime timestamp;
  final String message;

  const AchievementNotification({
    required this.achievement,
    required this.timestamp,
    required this.message,
  });

  @override
  List<Object?> get props => [achievement, timestamp, message];
}

/// Achievement recommendation
class AchievementRecommendation extends Equatable {
  final Achievement achievement;
  final double progress;
  final int priority;

  const AchievementRecommendation({
    required this.achievement,
    required this.progress,
    required this.priority,
  });

  String get priorityLabel {
    switch (priority) {
      case 3:
        return 'High';
      case 2:
        return 'Medium';
      default:
        return 'Low';
    }
  }

  @override
  List<Object?> get props => [achievement, progress, priority];
}
