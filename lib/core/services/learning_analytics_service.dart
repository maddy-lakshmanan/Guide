import 'package:equatable/equatable.dart';
import '../utils/logger.dart';
import '../error/failures.dart';
import 'package:dartz/dartz.dart';
import '../../features/learning/data/datasources/firestore_datasource.dart';

/// Service for learning analytics and personalized recommendations
class LearningAnalyticsService {
  final FirestoreDataSource _firestore;
  final AppLogger _logger = AppLogger();

  LearningAnalyticsService({
    FirestoreDataSource? firestore,
  }) : _firestore = firestore ?? FirestoreDataSource();

  // ==================== PROGRESS ANALYTICS ====================

  /// Get comprehensive learning analytics
  Future<Either<Failure, LearningAnalytics>> getAnalytics({
    required String userId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      _logger.info('Fetching learning analytics for user: $userId');

      // Fetch user progress data
      final progressData = await _firestore.getUserProgress(userId);

      // Fetch attention logs
      final attentionLogs = await _firestore.getAttentionLogs(
        userId: userId,
        startDate: startDate,
        endDate: endDate,
      );

      // Calculate analytics
      final completionRate = _calculateCompletionRate(progressData);
      final averageScore = _calculateAverageScore(progressData);
      final averageAttention = _calculateAverageAttention(attentionLogs);
      final timeSpent = _calculateTimeSpent(progressData);
      final strengthsWeaknesses = _analyzeStrengthsWeaknesses(progressData);
      final learningPatterns = _analyzeLearningPatterns(progressData, attentionLogs);
      final predictions = _generatePredictions(progressData);

      final analytics = LearningAnalytics(
        userId: userId,
        completionRate: completionRate,
        averageScore: averageScore,
        averageAttentionScore: averageAttention,
        totalTimeSpentMinutes: timeSpent,
        lessonsCompleted: progressData['completed_lessons'] ?? 0,
        lessonsInProgress: progressData['in_progress_lessons'] ?? 0,
        strengths: strengthsWeaknesses['strengths'] ?? [],
        weaknesses: strengthsWeaknesses['weaknesses'] ?? [],
        learningPatterns: learningPatterns,
        predictions: predictions,
        lastUpdated: DateTime.now(),
      );

      return Right(analytics);
    } catch (e) {
      _logger.error('Failed to fetch analytics: $e');
      return Left(ServerFailure('Failed to fetch analytics'));
    }
  }

  /// Get subject-specific analytics
  Future<Either<Failure, SubjectAnalytics>> getSubjectAnalytics({
    required String userId,
    required String subject,
  }) async {
    try {
      _logger.info('Fetching subject analytics: $subject');

      final progressData = await _firestore.getUserProgress(userId);

      final subjectData = progressData['subjects']?[subject] ?? {};

      final analytics = SubjectAnalytics(
        subject: subject,
        lessonsCompleted: subjectData['completed'] ?? 0,
        averageScore: subjectData['average_score'] ?? 0.0,
        timeSpentMinutes: subjectData['time_spent'] ?? 0,
        strengthAreas: List<String>.from(subjectData['strengths'] ?? []),
        improvementAreas: List<String>.from(subjectData['improvements'] ?? []),
        recommendedTopics: _getRecommendedTopics(subject, subjectData),
      );

      return Right(analytics);
    } catch (e) {
      _logger.error('Failed to fetch subject analytics: $e');
      return Left(ServerFailure('Failed to fetch subject analytics'));
    }
  }

  // ==================== PERSONALIZED RECOMMENDATIONS ====================

  /// Get personalized lesson recommendations
  Future<Either<Failure, List<LessonRecommendation>>> getRecommendations({
    required String userId,
    int limit = 10,
  }) async {
    try {
      _logger.info('Generating recommendations for user: $userId');

      final progressData = await _firestore.getUserProgress(userId);
      final recommendations = <LessonRecommendation>[];

      // Recommendation factors
      final userLevel = progressData['level'] ?? 1;
      final completedLessons = List<String>.from(
        progressData['completed_lesson_ids'] ?? [],
      );
      final inProgressLessons = List<String>.from(
        progressData['in_progress_lesson_ids'] ?? [],
      );
      final weakSubjects = List<String>.from(
        progressData['weak_subjects'] ?? [],
      );

      // Algorithm 1: Continue in-progress lessons
      for (final lessonId in inProgressLessons.take(3)) {
        recommendations.add(LessonRecommendation(
          lessonId: lessonId,
          reason: RecommendationReason.continueProgress,
          priority: RecommendationPriority.high,
          confidenceScore: 0.95,
        ));
      }

      // Algorithm 2: Address weak subjects
      for (final subject in weakSubjects.take(2)) {
        final lessonId = await _findLessonForSubject(subject, userLevel);
        if (lessonId != null && !completedLessons.contains(lessonId)) {
          recommendations.add(LessonRecommendation(
            lessonId: lessonId,
            reason: RecommendationReason.improveWeakness,
            priority: RecommendationPriority.high,
            confidenceScore: 0.85,
            metadata: {'subject': subject},
          ));
        }
      }

      // Algorithm 3: Next logical lessons (based on prerequisites)
      final nextLessons = await _findNextLogicalLessons(
        completedLessons,
        userLevel,
      );
      for (final lessonId in nextLessons.take(3)) {
        recommendations.add(LessonRecommendation(
          lessonId: lessonId,
          reason: RecommendationReason.nextInSequence,
          priority: RecommendationPriority.medium,
          confidenceScore: 0.80,
        ));
      }

      // Algorithm 4: Popular lessons at user's level
      final popularLessons = await _findPopularLessons(userLevel);
      for (final lessonId in popularLessons.take(2)) {
        if (!completedLessons.contains(lessonId)) {
          recommendations.add(LessonRecommendation(
            lessonId: lessonId,
            reason: RecommendationReason.popular,
            priority: RecommendationPriority.low,
            confidenceScore: 0.70,
          ));
        }
      }

      // Sort by priority and confidence
      recommendations.sort((a, b) {
        final priorityCompare = b.priority.index.compareTo(a.priority.index);
        if (priorityCompare != 0) return priorityCompare;
        return b.confidenceScore.compareTo(a.confidenceScore);
      });

      return Right(recommendations.take(limit).toList());
    } catch (e) {
      _logger.error('Failed to generate recommendations: $e');
      return Left(ServerFailure('Failed to generate recommendations'));
    }
  }

  /// Get difficulty adjustment recommendation
  Future<Either<Failure, DifficultyRecommendation>> getDifficultyRecommendation({
    required String userId,
    required String lessonId,
  }) async {
    try {
      _logger.info('Generating difficulty recommendation');

      final progressData = await _firestore.getLessonProgress(userId, lessonId);

      final attempts = progressData['attempts'] ?? 0;
      final averageScore = progressData['average_score'] ?? 0.0;
      final completionTime = progressData['average_completion_time'] ?? 0;

      String currentDifficulty = progressData['difficulty'] ?? 'medium';
      String recommendedDifficulty = currentDifficulty;
      String reason = '';

      // Difficulty adjustment logic
      if (averageScore >= 0.9 && attempts >= 2) {
        // Consistently high scores → increase difficulty
        recommendedDifficulty = _increaseDifficulty(currentDifficulty);
        reason = 'Consistently high performance indicates readiness for harder content';
      } else if (averageScore < 0.6 && attempts >= 3) {
        // Struggling → decrease difficulty
        recommendedDifficulty = _decreaseDifficulty(currentDifficulty);
        reason = 'Lower difficulty may improve learning outcomes';
      } else if (completionTime < 300 && averageScore >= 0.85) {
        // Fast completion with good scores → increase difficulty
        recommendedDifficulty = _increaseDifficulty(currentDifficulty);
        reason = 'Quick mastery suggests you\'re ready for more challenge';
      }

      return Right(DifficultyRecommendation(
        currentDifficulty: currentDifficulty,
        recommendedDifficulty: recommendedDifficulty,
        reason: reason,
        shouldChange: currentDifficulty != recommendedDifficulty,
        confidence: _calculateDifficultyConfidence(progressData),
      ));
    } catch (e) {
      _logger.error('Failed to generate difficulty recommendation: $e');
      return Left(ServerFailure('Failed to generate recommendation'));
    }
  }

  // ==================== PERFORMANCE PREDICTIONS ====================

  /// Predict likelihood of success for a lesson
  Future<Either<Failure, SuccessPrediction>> predictSuccess({
    required String userId,
    required String lessonId,
  }) async {
    try {
      _logger.info('Predicting success for lesson: $lessonId');

      final userProgress = await _firestore.getUserProgress(userId);

      // Factors for prediction
      final userLevel = userProgress['level'] ?? 1;
      final averageScore = userProgress['average_score'] ?? 0.0;
      final averageAttention = userProgress['average_attention'] ?? 0.0;
      final completionRate = userProgress['completion_rate'] ?? 0.0;

      // Simple prediction model (in production, use ML)
      double successProbability = 0.5; // Base probability

      // Factor 1: Average score history
      successProbability += (averageScore - 0.5) * 0.3;

      // Factor 2: Attention score
      successProbability += (averageAttention / 100) * 0.2;

      // Factor 3: Completion rate
      successProbability += completionRate * 0.3;

      // Factor 4: Level match
      // (Adjust based on lesson difficulty vs user level)
      successProbability += 0.2;

      // Clamp to 0-1 range
      successProbability = successProbability.clamp(0.0, 1.0);

      return Right(SuccessPrediction(
        lessonId: lessonId,
        successProbability: successProbability,
        estimatedCompletionMinutes: _estimateCompletionTime(userProgress),
        confidenceLevel: _calculatePredictionConfidence(userProgress),
        factors: {
          'average_score': averageScore,
          'attention': averageAttention,
          'completion_rate': completionRate,
        },
      ));
    } catch (e) {
      _logger.error('Failed to predict success: $e');
      return Left(ServerFailure('Failed to predict success'));
    }
  }

  // ==================== LEARNING PATTERNS ====================

  /// Analyze when user learns best
  LearningPatternAnalysis _analyzeLearningPatterns(
    Map<String, dynamic> progressData,
    List<Map<String, dynamic>> attentionLogs,
  ) {
    // Analyze time-of-day patterns
    final hourlyScores = <int, List<double>>{};
    final hourlyAttention = <int, List<double>>{};

    for (final log in attentionLogs) {
      final timestamp = DateTime.parse(log['timestamp']);
      final hour = timestamp.hour;
      final score = log['score'] ?? 0.0;

      hourlyAttention.putIfAbsent(hour, () => []).add(score.toDouble());
    }

    // Find peak performance hours
    int peakHour = 0;
    double maxAverage = 0.0;

    hourlyAttention.forEach((hour, scores) {
      final average = scores.reduce((a, b) => a + b) / scores.length;
      if (average > maxAverage) {
        maxAverage = average;
        peakHour = hour;
      }
    });

    return LearningPatternAnalysis(
      peakLearningHour: peakHour,
      averageSessionLength: progressData['average_session_length'] ?? 30,
      preferredDifficulty: progressData['preferred_difficulty'] ?? 'medium',
      mostActiveDay: progressData['most_active_day'] ?? 'Monday',
      consistencyScore: _calculateConsistencyScore(attentionLogs),
    );
  }

  // ==================== HELPER METHODS ====================

  double _calculateCompletionRate(Map<String, dynamic> data) {
    final completed = data['completed_lessons'] ?? 0;
    final started = data['started_lessons'] ?? 1;
    return (completed / started).clamp(0.0, 1.0);
  }

  double _calculateAverageScore(Map<String, dynamic> data) {
    return (data['average_score'] ?? 0.0).toDouble();
  }

  double _calculateAverageAttention(List<Map<String, dynamic>> logs) {
    if (logs.isEmpty) return 0.0;
    final sum = logs.fold<double>(
      0.0,
      (sum, log) => sum + (log['score'] ?? 0.0).toDouble(),
    );
    return sum / logs.length;
  }

  int _calculateTimeSpent(Map<String, dynamic> data) {
    return data['total_time_minutes'] ?? 0;
  }

  Map<String, List<String>> _analyzeStrengthsWeaknesses(
    Map<String, dynamic> data,
  ) {
    // Analyze subject performance
    final subjects = data['subjects'] as Map<String, dynamic>? ?? {};
    final strengths = <String>[];
    final weaknesses = <String>[];

    subjects.forEach((subject, subjectData) {
      final score = subjectData['average_score'] ?? 0.0;
      if (score >= 0.8) {
        strengths.add(subject);
      } else if (score < 0.6) {
        weaknesses.add(subject);
      }
    });

    return {'strengths': strengths, 'weaknesses': weaknesses};
  }

  PerformancePredictions _generatePredictions(Map<String, dynamic> data) {
    final completionRate = _calculateCompletionRate(data);
    final currentStreak = data['current_streak'] ?? 0;

    return PerformancePredictions(
      likelyToCompleteNext: completionRate > 0.7,
      estimatedNextLevelDays: _estimateDaysToNextLevel(data),
      streakContinuationProbability: _calculateStreakProbability(currentStreak),
    );
  }

  List<String> _getRecommendedTopics(String subject, Map<String, dynamic> data) {
    // In production, this would use more sophisticated logic
    return ['Topic 1', 'Topic 2', 'Topic 3'];
  }

  Future<String?> _findLessonForSubject(String subject, int level) async {
    // In production, query Firestore for appropriate lesson
    return null;
  }

  Future<List<String>> _findNextLogicalLessons(
    List<String> completed,
    int level,
  ) async {
    // In production, query based on prerequisite chains
    return [];
  }

  Future<List<String>> _findPopularLessons(int level) async {
    // In production, query lessons with high completion rates
    return [];
  }

  String _increaseDifficulty(String current) {
    switch (current) {
      case 'easy':
        return 'medium';
      case 'medium':
        return 'hard';
      default:
        return current;
    }
  }

  String _decreaseDifficulty(String current) {
    switch (current) {
      case 'hard':
        return 'medium';
      case 'medium':
        return 'easy';
      default:
        return current;
    }
  }

  double _calculateDifficultyConfidence(Map<String, dynamic> data) {
    final attempts = data['attempts'] ?? 0;
    // More attempts = higher confidence in recommendation
    return (attempts / 5).clamp(0.0, 1.0);
  }

  int _estimateCompletionTime(Map<String, dynamic> data) {
    return data['average_completion_time'] ?? 30;
  }

  String _calculatePredictionConfidence(Map<String, dynamic> data) {
    final lessonsCompleted = data['completed_lessons'] ?? 0;
    if (lessonsCompleted >= 20) return 'high';
    if (lessonsCompleted >= 10) return 'medium';
    return 'low';
  }

  double _calculateConsistencyScore(List<Map<String, dynamic>> logs) {
    if (logs.isEmpty) return 0.0;
    // Calculate based on regular activity
    return 0.75; // Placeholder
  }

  int _estimateDaysToNextLevel(Map<String, dynamic> data) {
    final currentXP = data['total_xp'] ?? 0;
    final dailyAverage = data['daily_xp_average'] ?? 100;
    final xpToNext = data['xp_to_next_level'] ?? 1000;

    if (dailyAverage == 0) return 999;
    return (xpToNext / dailyAverage).ceil();
  }

  double _calculateStreakProbability(int currentStreak) {
    // Longer streaks have higher continuation probability
    if (currentStreak >= 30) return 0.9;
    if (currentStreak >= 14) return 0.75;
    if (currentStreak >= 7) return 0.6;
    return 0.4;
  }
}

// ==================== MODELS ====================

/// Comprehensive learning analytics
class LearningAnalytics extends Equatable {
  final String userId;
  final double completionRate;
  final double averageScore;
  final double averageAttentionScore;
  final int totalTimeSpentMinutes;
  final int lessonsCompleted;
  final int lessonsInProgress;
  final List<String> strengths;
  final List<String> weaknesses;
  final LearningPatternAnalysis learningPatterns;
  final PerformancePredictions predictions;
  final DateTime lastUpdated;

  const LearningAnalytics({
    required this.userId,
    required this.completionRate,
    required this.averageScore,
    required this.averageAttentionScore,
    required this.totalTimeSpentMinutes,
    required this.lessonsCompleted,
    required this.lessonsInProgress,
    required this.strengths,
    required this.weaknesses,
    required this.learningPatterns,
    required this.predictions,
    required this.lastUpdated,
  });

  @override
  List<Object?> get props => [
        userId,
        completionRate,
        averageScore,
        averageAttentionScore,
        totalTimeSpentMinutes,
        lessonsCompleted,
        lessonsInProgress,
        strengths,
        weaknesses,
        learningPatterns,
        predictions,
        lastUpdated,
      ];
}

/// Subject-specific analytics
class SubjectAnalytics extends Equatable {
  final String subject;
  final int lessonsCompleted;
  final double averageScore;
  final int timeSpentMinutes;
  final List<String> strengthAreas;
  final List<String> improvementAreas;
  final List<String> recommendedTopics;

  const SubjectAnalytics({
    required this.subject,
    required this.lessonsCompleted,
    required this.averageScore,
    required this.timeSpentMinutes,
    required this.strengthAreas,
    required this.improvementAreas,
    required this.recommendedTopics,
  });

  @override
  List<Object?> get props => [
        subject,
        lessonsCompleted,
        averageScore,
        timeSpentMinutes,
        strengthAreas,
        improvementAreas,
        recommendedTopics,
      ];
}

/// Lesson recommendation
class LessonRecommendation extends Equatable {
  final String lessonId;
  final RecommendationReason reason;
  final RecommendationPriority priority;
  final double confidenceScore;
  final Map<String, dynamic>? metadata;

  const LessonRecommendation({
    required this.lessonId,
    required this.reason,
    required this.priority,
    required this.confidenceScore,
    this.metadata,
  });

  @override
  List<Object?> get props => [
        lessonId,
        reason,
        priority,
        confidenceScore,
        metadata,
      ];
}

enum RecommendationReason {
  continueProgress,
  improveWeakness,
  nextInSequence,
  popular,
  personalized,
}

enum RecommendationPriority { high, medium, low }

/// Difficulty recommendation
class DifficultyRecommendation extends Equatable {
  final String currentDifficulty;
  final String recommendedDifficulty;
  final String reason;
  final bool shouldChange;
  final double confidence;

  const DifficultyRecommendation({
    required this.currentDifficulty,
    required this.recommendedDifficulty,
    required this.reason,
    required this.shouldChange,
    required this.confidence,
  });

  @override
  List<Object?> get props => [
        currentDifficulty,
        recommendedDifficulty,
        reason,
        shouldChange,
        confidence,
      ];
}

/// Success prediction
class SuccessPrediction extends Equatable {
  final String lessonId;
  final double successProbability;
  final int estimatedCompletionMinutes;
  final String confidenceLevel;
  final Map<String, dynamic> factors;

  const SuccessPrediction({
    required this.lessonId,
    required this.successProbability,
    required this.estimatedCompletionMinutes,
    required this.confidenceLevel,
    required this.factors,
  });

  @override
  List<Object?> get props => [
        lessonId,
        successProbability,
        estimatedCompletionMinutes,
        confidenceLevel,
        factors,
      ];
}

/// Learning pattern analysis
class LearningPatternAnalysis extends Equatable {
  final int peakLearningHour;
  final int averageSessionLength;
  final String preferredDifficulty;
  final String mostActiveDay;
  final double consistencyScore;

  const LearningPatternAnalysis({
    required this.peakLearningHour,
    required this.averageSessionLength,
    required this.preferredDifficulty,
    required this.mostActiveDay,
    required this.consistencyScore,
  });

  @override
  List<Object?> get props => [
        peakLearningHour,
        averageSessionLength,
        preferredDifficulty,
        mostActiveDay,
        consistencyScore,
      ];
}

/// Performance predictions
class PerformancePredictions extends Equatable {
  final bool likelyToCompleteNext;
  final int estimatedNextLevelDays;
  final double streakContinuationProbability;

  const PerformancePredictions({
    required this.likelyToCompleteNext,
    required this.estimatedNextLevelDays,
    required this.streakContinuationProbability,
  });

  @override
  List<Object?> get props => [
        likelyToCompleteNext,
        estimatedNextLevelDays,
        streakContinuationProbability,
      ];
}
