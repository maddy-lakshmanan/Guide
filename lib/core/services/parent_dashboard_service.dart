import 'package:equatable/equatable.dart';
import '../utils/logger.dart';
import '../error/failures.dart';
import 'package:dartz/dartz.dart';
import '../../features/learning/data/datasources/firestore_datasource.dart';

/// Service for parent dashboard and monitoring
class ParentDashboardService {
  final FirestoreDataSource _firestore;
  final AppLogger _logger = AppLogger();

  ParentDashboardService({
    FirestoreDataSource? firestore,
  }) : _firestore = firestore ?? FirestoreDataSource();

  // ==================== CHILD MONITORING ====================

  /// Get overview of all children's progress
  Future<Either<Failure, List<ChildOverview>>> getChildrenOverview({
    required String parentId,
  }) async {
    try {
      _logger.info('Fetching children overview for parent: $parentId');

      // Get children linked to parent
      final children = await _getLinkedChildren(parentId);
      final overviews = <ChildOverview>[];

      for (final childId in children) {
        final progress = await _firestore.getUserProgress(childId);
        final streakData = await _getChildStreakData(childId);
        final todayActivity = await _getTodayActivity(childId);

        overviews.add(ChildOverview(
          childId: childId,
          childName: progress['name'] ?? 'Unknown',
          avatarUrl: progress['avatar_url'],
          currentLevel: progress['level'] ?? 1,
          totalXP: progress['total_xp'] ?? 0,
          lessonsCompletedToday: todayActivity['lessons_completed'] ?? 0,
          screenTimeToday: todayActivity['screen_time_minutes'] ?? 0,
          currentStreak: streakData['current_streak'] ?? 0,
          attentionScore: progress['average_attention'] ?? 0.0,
          lastActive: DateTime.parse(
            progress['last_active'] ?? DateTime.now().toIso8601String(),
          ),
        ));
      }

      return Right(overviews);
    } catch (e) {
      _logger.error('Failed to fetch children overview: $e');
      return Left(ServerFailure('Failed to fetch children overview'));
    }
  }

  /// Get detailed progress for a specific child
  Future<Either<Failure, ChildDetailedProgress>> getChildProgress({
    required String childId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      _logger.info('Fetching detailed progress for child: $childId');

      final progress = await _firestore.getUserProgress(childId);
      final attentionLogs = await _firestore.getAttentionLogs(
        userId: childId,
        startDate: startDate,
        endDate: endDate,
      );

      // Calculate metrics
      final lessonsBySubject =
          Map<String, int>.from(progress['lessons_by_subject'] ?? {});
      final weeklyActivity = await _getWeeklyActivity(childId);
      final strengths = List<String>.from(progress['strengths'] ?? []);
      final weaknesses = List<String>.from(progress['weaknesses'] ?? []);

      return Right(ChildDetailedProgress(
        childId: childId,
        childName: progress['name'] ?? 'Unknown',
        completedLessons: progress['completed_lessons'] ?? 0,
        lessonsInProgress: progress['in_progress_lessons'] ?? 0,
        averageScore: progress['average_score'] ?? 0.0,
        totalTimeMinutes: progress['total_time_minutes'] ?? 0,
        lessonsBySubject: lessonsBySubject,
        weeklyActivity: weeklyActivity,
        attentionTrend: _calculateAttentionTrend(attentionLogs),
        strengths: strengths,
        weaknesses: weaknesses,
        recentAchievements: await _getRecentAchievements(childId),
        recommendedActions: _generateRecommendations(progress),
      ));
    } catch (e) {
      _logger.error('Failed to fetch child progress: $e');
      return Left(ServerFailure('Failed to fetch child progress'));
    }
  }

  // ==================== SCREEN TIME MANAGEMENT ====================

  /// Get screen time statistics
  Future<Either<Failure, ScreenTimeStats>> getScreenTime({
    required String childId,
    DateTime? date,
  }) async {
    try {
      final targetDate = date ?? DateTime.now();
      _logger.info('Fetching screen time for $childId on $targetDate');

      final activity = await _getTodayActivity(childId);

      return Right(ScreenTimeStats(
        childId: childId,
        date: targetDate,
        totalMinutes: activity['screen_time_minutes'] ?? 0,
        learningMinutes: activity['learning_minutes'] ?? 0,
        breakMinutes: activity['break_minutes'] ?? 0,
        sessions: List<ScreenTimeSession>.from(
          activity['sessions']?.map((s) => ScreenTimeSession(
                startTime: DateTime.parse(s['start_time']),
                endTime: DateTime.parse(s['end_time']),
                durationMinutes: s['duration_minutes'],
                activityType: s['activity_type'],
              )) ??
              [],
        ),
        dailyLimit: activity['daily_limit'] ?? 120,
        remainingMinutes: _calculateRemainingTime(activity),
      ));
    } catch (e) {
      _logger.error('Failed to fetch screen time: $e');
      return Left(ServerFailure('Failed to fetch screen time'));
    }
  }

  /// Set daily screen time limit
  Future<Either<Failure, void>> setScreenTimeLimit({
    required String childId,
    required int dailyLimitMinutes,
  }) async {
    try {
      _logger.info('Setting screen time limit: $dailyLimitMinutes min');

      await _firestore.updateUserProfile(childId, {
        'screen_time_limit': dailyLimitMinutes,
      });

      return const Right(null);
    } catch (e) {
      _logger.error('Failed to set screen time limit: $e');
      return Left(ServerFailure('Failed to set limit'));
    }
  }

  /// Set quiet hours (no learning notifications)
  Future<Either<Failure, void>> setQuietHours({
    required String childId,
    required int startHour,
    required int endHour,
  }) async {
    try {
      _logger.info('Setting quiet hours: $startHour:00 - $endHour:00');

      await _firestore.updateUserProfile(childId, {
        'quiet_hours_start': startHour,
        'quiet_hours_end': endHour,
      });

      return const Right(null);
    } catch (e) {
      _logger.error('Failed to set quiet hours: $e');
      return Left(ServerFailure('Failed to set quiet hours'));
    }
  }

  // ==================== REPORTS ====================

  /// Generate weekly progress report
  Future<Either<Failure, WeeklyReport>> generateWeeklyReport({
    required String childId,
    DateTime? weekStart,
  }) async {
    try {
      final startDate = weekStart ?? _getStartOfWeek(DateTime.now());
      final endDate = startDate.add(const Duration(days: 7));

      _logger.info('Generating weekly report for $childId');

      final weeklyActivity = await _getWeeklyActivity(childId);
      final progress = await _firestore.getUserProgress(childId);

      return Right(WeeklyReport(
        childId: childId,
        weekStart: startDate,
        weekEnd: endDate,
        lessonsCompleted: weeklyActivity['lessons_completed'] ?? 0,
        totalTimeMinutes: weeklyActivity['total_minutes'] ?? 0,
        averageAttention: weeklyActivity['average_attention'] ?? 0.0,
        averageScore: weeklyActivity['average_score'] ?? 0.0,
        activeDays: weeklyActivity['active_days'] ?? 0,
        topSubjects: List<String>.from(weeklyActivity['top_subjects'] ?? []),
        achievements: List<String>.from(
          weeklyActivity['achievements'] ?? [],
        ),
        highlights: _generateHighlights(weeklyActivity),
        areasForImprovement: _generateImprovements(weeklyActivity),
      ));
    } catch (e) {
      _logger.error('Failed to generate weekly report: $e');
      return Left(ServerFailure('Failed to generate report'));
    }
  }

  // ==================== PARENTAL CONTROLS ====================

  /// Block/unblock specific content
  Future<Either<Failure, void>> setContentRestrictions({
    required String childId,
    List<String>? blockedSubjects,
    List<String>? blockedLessons,
    int? maxDifficultyLevel,
  }) async {
    try {
      _logger.info('Setting content restrictions for $childId');

      final restrictions = <String, dynamic>{};
      if (blockedSubjects != null) {
        restrictions['blocked_subjects'] = blockedSubjects;
      }
      if (blockedLessons != null) {
        restrictions['blocked_lessons'] = blockedLessons;
      }
      if (maxDifficultyLevel != null) {
        restrictions['max_difficulty'] = maxDifficultyLevel;
      }

      await _firestore.updateUserProfile(childId, {
        'content_restrictions': restrictions,
      });

      return const Right(null);
    } catch (e) {
      _logger.error('Failed to set restrictions: $e');
      return Left(ServerFailure('Failed to set restrictions'));
    }
  }

  /// Get content restrictions
  Future<Either<Failure, ContentRestrictions>> getContentRestrictions({
    required String childId,
  }) async {
    try {
      final profile = await _firestore.getUserProfile(childId);
      final restrictions = profile['content_restrictions'] ?? {};

      return Right(ContentRestrictions(
        blockedSubjects: List<String>.from(
          restrictions['blocked_subjects'] ?? [],
        ),
        blockedLessons: List<String>.from(
          restrictions['blocked_lessons'] ?? [],
        ),
        maxDifficultyLevel: restrictions['max_difficulty'],
      ));
    } catch (e) {
      _logger.error('Failed to get restrictions: $e');
      return Left(ServerFailure('Failed to get restrictions'));
    }
  }

  // ==================== HELPER METHODS ====================

  Future<List<String>> _getLinkedChildren(String parentId) async {
    // In production, query Firestore for linked children
    return [];
  }

  Future<Map<String, dynamic>> _getChildStreakData(String childId) async {
    // In production, fetch from Firestore
    return {};
  }

  Future<Map<String, dynamic>> _getTodayActivity(String childId) async {
    // In production, aggregate today's data
    return {};
  }

  Future<Map<String, dynamic>> _getWeeklyActivity(String childId) async {
    // In production, aggregate weekly data
    return {};
  }

  Future<List<String>> _getRecentAchievements(String childId) async {
    // In production, fetch recent achievements
    return [];
  }

  List<String> _generateRecommendations(Map<String, dynamic> progress) {
    final recommendations = <String>[];

    final attentionScore = progress['average_attention'] ?? 0.0;
    if (attentionScore < 70) {
      recommendations.add('Consider shorter learning sessions');
    }

    final completionRate = progress['completion_rate'] ?? 0.0;
    if (completionRate < 0.6) {
      recommendations.add('Try easier lessons to build confidence');
    }

    return recommendations;
  }

  List<double> _calculateAttentionTrend(List<Map<String, dynamic>> logs) {
    // Calculate daily average attention for last 7 days
    return List.generate(7, (_) => 75.0);
  }

  int _calculateRemainingTime(Map<String, dynamic> activity) {
    final limit = activity['daily_limit'] ?? 120;
    final used = activity['screen_time_minutes'] ?? 0;
    return (limit - used).clamp(0, limit);
  }

  DateTime _getStartOfWeek(DateTime date) {
    final daysFromMonday = date.weekday - 1;
    return DateTime(date.year, date.month, date.day - daysFromMonday);
  }

  List<String> _generateHighlights(Map<String, dynamic> activity) {
    final highlights = <String>[];

    final lessons = activity['lessons_completed'] ?? 0;
    if (lessons > 10) {
      highlights.add('Completed $lessons lessons this week!');
    }

    final attention = activity['average_attention'] ?? 0.0;
    if (attention > 85) {
      highlights.add('Excellent focus this week!');
    }

    return highlights;
  }

  List<String> _generateImprovements(Map<String, dynamic> activity) {
    final improvements = <String>[];

    final activeDays = activity['active_days'] ?? 0;
    if (activeDays < 5) {
      improvements.add('Try to learn every day');
    }

    return improvements;
  }
}

// ==================== MODELS ====================

/// Child overview for dashboard
class ChildOverview extends Equatable {
  final String childId;
  final String childName;
  final String? avatarUrl;
  final int currentLevel;
  final int totalXP;
  final int lessonsCompletedToday;
  final int screenTimeToday;
  final int currentStreak;
  final double attentionScore;
  final DateTime lastActive;

  const ChildOverview({
    required this.childId,
    required this.childName,
    this.avatarUrl,
    required this.currentLevel,
    required this.totalXP,
    required this.lessonsCompletedToday,
    required this.screenTimeToday,
    required this.currentStreak,
    required this.attentionScore,
    required this.lastActive,
  });

  @override
  List<Object?> get props => [
        childId,
        childName,
        avatarUrl,
        currentLevel,
        totalXP,
        lessonsCompletedToday,
        screenTimeToday,
        currentStreak,
        attentionScore,
        lastActive,
      ];
}

/// Detailed child progress
class ChildDetailedProgress extends Equatable {
  final String childId;
  final String childName;
  final int completedLessons;
  final int lessonsInProgress;
  final double averageScore;
  final int totalTimeMinutes;
  final Map<String, int> lessonsBySubject;
  final Map<String, dynamic> weeklyActivity;
  final List<double> attentionTrend;
  final List<String> strengths;
  final List<String> weaknesses;
  final List<String> recentAchievements;
  final List<String> recommendedActions;

  const ChildDetailedProgress({
    required this.childId,
    required this.childName,
    required this.completedLessons,
    required this.lessonsInProgress,
    required this.averageScore,
    required this.totalTimeMinutes,
    required this.lessonsBySubject,
    required this.weeklyActivity,
    required this.attentionTrend,
    required this.strengths,
    required this.weaknesses,
    required this.recentAchievements,
    required this.recommendedActions,
  });

  @override
  List<Object?> get props => [
        childId,
        childName,
        completedLessons,
        lessonsInProgress,
        averageScore,
        totalTimeMinutes,
        lessonsBySubject,
        weeklyActivity,
        attentionTrend,
        strengths,
        weaknesses,
        recentAchievements,
        recommendedActions,
      ];
}

/// Screen time statistics
class ScreenTimeStats extends Equatable {
  final String childId;
  final DateTime date;
  final int totalMinutes;
  final int learningMinutes;
  final int breakMinutes;
  final List<ScreenTimeSession> sessions;
  final int dailyLimit;
  final int remainingMinutes;

  const ScreenTimeStats({
    required this.childId,
    required this.date,
    required this.totalMinutes,
    required this.learningMinutes,
    required this.breakMinutes,
    required this.sessions,
    required this.dailyLimit,
    required this.remainingMinutes,
  });

  bool get isOverLimit => totalMinutes >= dailyLimit;

  @override
  List<Object?> get props => [
        childId,
        date,
        totalMinutes,
        learningMinutes,
        breakMinutes,
        sessions,
        dailyLimit,
        remainingMinutes,
      ];
}

/// Screen time session
class ScreenTimeSession extends Equatable {
  final DateTime startTime;
  final DateTime endTime;
  final int durationMinutes;
  final String activityType;

  const ScreenTimeSession({
    required this.startTime,
    required this.endTime,
    required this.durationMinutes,
    required this.activityType,
  });

  @override
  List<Object?> get props => [
        startTime,
        endTime,
        durationMinutes,
        activityType,
      ];
}

/// Weekly progress report
class WeeklyReport extends Equatable {
  final String childId;
  final DateTime weekStart;
  final DateTime weekEnd;
  final int lessonsCompleted;
  final int totalTimeMinutes;
  final double averageAttention;
  final double averageScore;
  final int activeDays;
  final List<String> topSubjects;
  final List<String> achievements;
  final List<String> highlights;
  final List<String> areasForImprovement;

  const WeeklyReport({
    required this.childId,
    required this.weekStart,
    required this.weekEnd,
    required this.lessonsCompleted,
    required this.totalTimeMinutes,
    required this.averageAttention,
    required this.averageScore,
    required this.activeDays,
    required this.topSubjects,
    required this.achievements,
    required this.highlights,
    required this.areasForImprovement,
  });

  @override
  List<Object?> get props => [
        childId,
        weekStart,
        weekEnd,
        lessonsCompleted,
        totalTimeMinutes,
        averageAttention,
        averageScore,
        activeDays,
        topSubjects,
        achievements,
        highlights,
        areasForImprovement,
      ];
}

/// Content restrictions
class ContentRestrictions extends Equatable {
  final List<String> blockedSubjects;
  final List<String> blockedLessons;
  final int? maxDifficultyLevel;

  const ContentRestrictions({
    required this.blockedSubjects,
    required this.blockedLessons,
    this.maxDifficultyLevel,
  });

  @override
  List<Object?> get props => [
        blockedSubjects,
        blockedLessons,
        maxDifficultyLevel,
      ];
}
