import 'package:equatable/equatable.dart';

/// Learning path with lesson sequencing
class LearningPath extends Equatable {
  final String id;
  final String title;
  final String description;
  final List<String> lessonIds;
  final String subject;
  final int gradeLevel;
  final DifficultyLevel difficulty;
  final int estimatedHours;

  const LearningPath({
    required this.id,
    required this.title,
    required this.description,
    required this.lessonIds,
    required this.subject,
    required this.gradeLevel,
    required this.difficulty,
    required this.estimatedHours,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        lessonIds,
        subject,
        gradeLevel,
        difficulty,
        estimatedHours,
      ];
}

enum DifficultyLevel {
  beginner,
  intermediate,
  advanced,
  expert,
}

/// Lesson sequence with prerequisites and unlocking logic
class LessonSequence extends Equatable {
  final String lessonId;
  final List<String> prerequisiteLessonIds;
  final List<String> nextLessonIds;
  final int sequenceOrder;
  final bool isOptional;
  final UnlockCondition unlockCondition;

  const LessonSequence({
    required this.lessonId,
    this.prerequisiteLessonIds = const [],
    this.nextLessonIds = const [],
    required this.sequenceOrder,
    this.isOptional = false,
    required this.unlockCondition,
  });

  @override
  List<Object?> get props => [
        lessonId,
        prerequisiteLessonIds,
        nextLessonIds,
        sequenceOrder,
        isOptional,
        unlockCondition,
      ];
}

/// Conditions for unlocking a lesson
class UnlockCondition extends Equatable {
  final UnlockType type;
  final double? minimumScore; // For quiz-based unlocking (0.0-1.0)
  final int? minimumXP; // For XP-based unlocking
  final List<String>? requiredAchievementIds; // For achievement-based unlocking
  final int? minimumStreak; // For streak-based unlocking
  final DateTime? availableAfter; // For time-based unlocking

  const UnlockCondition({
    required this.type,
    this.minimumScore,
    this.minimumXP,
    this.requiredAchievementIds,
    this.minimumStreak,
    this.availableAfter,
  });

  bool isSatisfied({
    required double currentScore,
    required int currentXP,
    required List<String> unlockedAchievements,
    required int currentStreak,
  }) {
    switch (type) {
      case UnlockType.always:
        return true;
      case UnlockType.score:
        return minimumScore != null && currentScore >= minimumScore!;
      case UnlockType.xp:
        return minimumXP != null && currentXP >= minimumXP!;
      case UnlockType.achievement:
        return requiredAchievementIds != null &&
            requiredAchievementIds!
                .every((id) => unlockedAchievements.contains(id));
      case UnlockType.streak:
        return minimumStreak != null && currentStreak >= minimumStreak!;
      case UnlockType.time:
        return availableAfter != null &&
            DateTime.now().isAfter(availableAfter!);
      case UnlockType.prerequisite:
        return true; // Handled separately by prerequisite checking
    }
  }

  @override
  List<Object?> get props => [
        type,
        minimumScore,
        minimumXP,
        requiredAchievementIds,
        minimumStreak,
        availableAfter,
      ];
}

enum UnlockType {
  always, // Always unlocked
  score, // Requires minimum quiz score
  xp, // Requires minimum XP
  achievement, // Requires specific achievements
  streak, // Requires minimum learning streak
  time, // Unlocked after specific date
  prerequisite, // Requires completing prerequisite lessons
}

/// Adaptive difficulty adjustment
class DifficultyAdjustment extends Equatable {
  final String userId;
  final String lessonId;
  final DifficultyLevel currentDifficulty;
  final DifficultyLevel recommendedDifficulty;
  final double performanceScore; // 0.0-1.0
  final int attemptCount;
  final DateTime lastAttemptAt;
  final String reason;

  const DifficultyAdjustment({
    required this.userId,
    required this.lessonId,
    required this.currentDifficulty,
    required this.recommendedDifficulty,
    required this.performanceScore,
    required this.attemptCount,
    required this.lastAttemptAt,
    required this.reason,
  });

  bool get shouldIncrease =>
      performanceScore >= 0.9 &&
      recommendedDifficulty.index > currentDifficulty.index;

  bool get shouldDecrease =>
      performanceScore < 0.5 &&
      recommendedDifficulty.index < currentDifficulty.index;

  @override
  List<Object?> get props => [
        userId,
        lessonId,
        currentDifficulty,
        recommendedDifficulty,
        performanceScore,
        attemptCount,
        lastAttemptAt,
        reason,
      ];
}

/// Lesson dependency graph
class LessonDependencyGraph extends Equatable {
  final Map<String, List<String>> adjacencyList;

  const LessonDependencyGraph({
    required this.adjacencyList,
  });

  /// Get all prerequisites for a lesson
  List<String> getPrerequisites(String lessonId) {
    return adjacencyList[lessonId] ?? [];
  }

  /// Get all lessons that depend on this lesson
  List<String> getDependents(String lessonId) {
    final dependents = <String>[];
    for (final entry in adjacencyList.entries) {
      if (entry.value.contains(lessonId)) {
        dependents.add(entry.key);
      }
    }
    return dependents;
  }

  /// Check if lesson is unlocked based on completed prerequisites
  bool isUnlocked(String lessonId, Set<String> completedLessonIds) {
    final prerequisites = getPrerequisites(lessonId);
    return prerequisites.every((id) => completedLessonIds.contains(id));
  }

  /// Get all currently unlocked lessons
  List<String> getUnlockedLessons(Set<String> completedLessonIds) {
    return adjacencyList.keys
        .where((id) => isUnlocked(id, completedLessonIds))
        .toList();
  }

  /// Get recommended next lessons
  List<String> getRecommendedNext(Set<String> completedLessonIds) {
    final unlocked = getUnlockedLessons(completedLessonIds);
    return unlocked.where((id) => !completedLessonIds.contains(id)).toList();
  }

  @override
  List<Object?> get props => [adjacencyList];
}
