import 'package:equatable/equatable.dart';
import '../utils/logger.dart';

/// Manager for XP (Experience Points) and leveling system
class XPManager {
  final AppLogger _logger = AppLogger();

  // XP reward constants
  static const int xpLessonComplete = 100;
  static const int xpQuizPass = 50;
  static const int xpQuizPerfect = 100;
  static const int xpGameComplete = 75;
  static const int xpDailyStreak = 25;
  static const int xpWeeklyStreak = 100;
  static const int xpAchievementUnlock = 50;

  // Multipliers
  static const double difficultyMultiplierEasy = 1.0;
  static const double difficultyMultiplierMedium = 1.5;
  static const double difficultyMultiplierHard = 2.0;
  static const double streakMultiplierBase = 0.1; // 10% per streak day

  // ==================== XP CALCULATION ====================

  /// Calculate XP for completing a lesson
  int calculateLessonXP({
    required String difficulty,
    required int timeSpentSeconds,
    required int attentionScore,
    int? streak,
  }) {
    double baseXP = xpLessonComplete.toDouble();

    // Difficulty multiplier
    final difficultyMultiplier = _getDifficultyMultiplier(difficulty);
    baseXP *= difficultyMultiplier;

    // Time bonus (up to 20% bonus for quick completion)
    final timeBonus = _calculateTimeBonus(timeSpentSeconds);
    baseXP *= (1.0 + timeBonus);

    // Attention bonus (up to 30% bonus for high attention)
    final attentionBonus = (attentionScore / 100) * 0.3;
    baseXP *= (1.0 + attentionBonus);

    // Streak bonus
    if (streak != null && streak > 0) {
      final streakBonus = streak * streakMultiplierBase;
      baseXP *= (1.0 + streakBonus);
    }

    final totalXP = baseXP.round();
    _logger.info('Lesson XP calculated: $totalXP (base: $xpLessonComplete)');
    return totalXP;
  }

  /// Calculate XP for quiz completion
  int calculateQuizXP({
    required int score,
    required int totalQuestions,
    required int timeSpentSeconds,
    required int attempts,
  }) {
    final percentage = (score / totalQuestions) * 100;
    double baseXP = percentage >= 100 ? xpQuizPerfect.toDouble() : xpQuizPass.toDouble();

    // Score bonus
    final scoreBonus = (percentage / 100) * 0.5; // Up to 50% bonus
    baseXP *= (1.0 + scoreBonus);

    // First attempt bonus (20% bonus)
    if (attempts == 1) {
      baseXP *= 1.2;
    }

    // Speed bonus (up to 15% bonus)
    final speedBonus = _calculateSpeedBonus(timeSpentSeconds, totalQuestions);
    baseXP *= (1.0 + speedBonus);

    final totalXP = baseXP.round();
    _logger.info('Quiz XP calculated: $totalXP (score: $percentage%)');
    return totalXP;
  }

  /// Calculate XP for game completion
  int calculateGameXP({
    required int score,
    required int maxScore,
    required int timeSpentSeconds,
    required String gameType,
  }) {
    double baseXP = xpGameComplete.toDouble();

    // Score percentage bonus
    final percentage = (score / maxScore) * 100;
    final scoreBonus = (percentage / 100) * 0.5;
    baseXP *= (1.0 + scoreBonus);

    // Game type multiplier
    final gameMultiplier = _getGameTypeMultiplier(gameType);
    baseXP *= gameMultiplier;

    final totalXP = baseXP.round();
    _logger.info('Game XP calculated: $totalXP (score: $percentage%)');
    return totalXP;
  }

  /// Calculate XP for daily streak
  int calculateStreakXP(int streakDays) {
    if (streakDays <= 0) return 0;

    // Base streak XP
    int xp = xpDailyStreak * streakDays;

    // Weekly milestone bonus
    final weeksMilestone = streakDays ~/ 7;
    xp += weeksMilestone * xpWeeklyStreak;

    _logger.info('Streak XP calculated: $xp (${streakDays} days)');
    return xp;
  }

  /// Calculate XP for achievement unlock
  int calculateAchievementXP(String achievementTier) {
    final multiplier = _getAchievementTierMultiplier(achievementTier);
    final xp = (xpAchievementUnlock * multiplier).round();
    _logger.info('Achievement XP calculated: $xp ($achievementTier tier)');
    return xp;
  }

  // ==================== LEVEL CALCULATION ====================

  /// Calculate level from total XP
  int calculateLevel(int totalXP) {
    // Formula: level = floor(sqrt(totalXP / 100))
    // This creates a smooth progression curve
    return (totalXP / 100).sqrt().floor() + 1;
  }

  /// Calculate XP required for next level
  int xpForNextLevel(int currentLevel) {
    // Inverse of level formula
    final nextLevel = currentLevel + 1;
    return (nextLevel * nextLevel * 100) - (currentLevel * currentLevel * 100);
  }

  /// Calculate total XP required for a level
  int totalXPForLevel(int level) {
    return level * level * 100;
  }

  /// Calculate progress to next level (0.0 - 1.0)
  double progressToNextLevel(int totalXP) {
    final currentLevel = calculateLevel(totalXP);
    final currentLevelXP = totalXPForLevel(currentLevel - 1);
    final nextLevelXP = totalXPForLevel(currentLevel);
    final xpInCurrentLevel = totalXP - currentLevelXP;
    final xpNeededForLevel = nextLevelXP - currentLevelXP;

    return xpInCurrentLevel / xpNeededForLevel;
  }

  /// Get level details
  LevelInfo getLevelInfo(int totalXP) {
    final level = calculateLevel(totalXP);
    final currentLevelXP = totalXPForLevel(level - 1);
    final nextLevelXP = totalXPForLevel(level);
    final xpInCurrentLevel = totalXP - currentLevelXP;
    final xpToNextLevel = nextLevelXP - totalXP;
    final progress = progressToNextLevel(totalXP);

    return LevelInfo(
      level: level,
      totalXP: totalXP,
      xpInCurrentLevel: xpInCurrentLevel,
      xpToNextLevel: xpToNextLevel,
      progress: progress,
      levelTitle: _getLevelTitle(level),
    );
  }

  // ==================== XP HISTORY ====================

  /// Record XP transaction
  XPTransaction recordTransaction({
    required String userId,
    required int xpAmount,
    required XPSource source,
    required String sourceId,
    String? description,
    Map<String, dynamic>? metadata,
  }) {
    final transaction = XPTransaction(
      userId: userId,
      xpAmount: xpAmount,
      source: source,
      sourceId: sourceId,
      description: description,
      metadata: metadata,
      timestamp: DateTime.now(),
    );

    _logger.info(
      'XP transaction recorded: ${transaction.xpAmount} XP from ${transaction.source.name}',
    );

    return transaction;
  }

  // ==================== HELPER METHODS ====================

  double _getDifficultyMultiplier(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return difficultyMultiplierEasy;
      case 'medium':
        return difficultyMultiplierMedium;
      case 'hard':
        return difficultyMultiplierHard;
      default:
        return 1.0;
    }
  }

  double _calculateTimeBonus(int timeSpentSeconds) {
    // Reward faster completion (up to 20% bonus)
    // Optimal time: 5-10 minutes
    if (timeSpentSeconds < 300) {
      // Less than 5 minutes: 20% bonus
      return 0.2;
    } else if (timeSpentSeconds < 600) {
      // 5-10 minutes: 10% bonus
      return 0.1;
    }
    return 0.0;
  }

  double _calculateSpeedBonus(int timeSpentSeconds, int totalQuestions) {
    // Speed bonus for quizzes (up to 15%)
    final secondsPerQuestion = timeSpentSeconds / totalQuestions;
    if (secondsPerQuestion < 10) {
      return 0.15;
    } else if (secondsPerQuestion < 20) {
      return 0.10;
    } else if (secondsPerQuestion < 30) {
      return 0.05;
    }
    return 0.0;
  }

  double _getGameTypeMultiplier(String gameType) {
    switch (gameType.toLowerCase()) {
      case 'puzzle':
        return 1.2;
      case 'matching':
        return 1.0;
      case 'draganddrop':
        return 1.1;
      case 'simulation':
        return 1.5;
      case 'adventure':
        return 1.3;
      default:
        return 1.0;
    }
  }

  double _getAchievementTierMultiplier(String tier) {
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

  String _getLevelTitle(int level) {
    if (level >= 100) return 'Grand Master';
    if (level >= 80) return 'Master';
    if (level >= 60) return 'Expert';
    if (level >= 40) return 'Advanced';
    if (level >= 20) return 'Intermediate';
    if (level >= 10) return 'Beginner';
    return 'Novice';
  }
}

// ==================== MODELS ====================

/// XP source types
enum XPSource {
  lessonComplete,
  quizPass,
  quizPerfect,
  gameComplete,
  dailyStreak,
  weeklyStreak,
  achievementUnlock,
  bonus,
}

/// XP transaction record
class XPTransaction extends Equatable {
  final String userId;
  final int xpAmount;
  final XPSource source;
  final String sourceId;
  final String? description;
  final Map<String, dynamic>? metadata;
  final DateTime timestamp;

  const XPTransaction({
    required this.userId,
    required this.xpAmount,
    required this.source,
    required this.sourceId,
    this.description,
    this.metadata,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [
        userId,
        xpAmount,
        source,
        sourceId,
        description,
        metadata,
        timestamp,
      ];
}

/// Level information
class LevelInfo extends Equatable {
  final int level;
  final int totalXP;
  final int xpInCurrentLevel;
  final int xpToNextLevel;
  final double progress;
  final String levelTitle;

  const LevelInfo({
    required this.level,
    required this.totalXP,
    required this.xpInCurrentLevel,
    required this.xpToNextLevel,
    required this.progress,
    required this.levelTitle,
  });

  @override
  List<Object?> get props => [
        level,
        totalXP,
        xpInCurrentLevel,
        xpToNextLevel,
        progress,
        levelTitle,
      ];
}
