import 'package:equatable/equatable.dart';

/// Attention data entity representing monitoring results
class AttentionData extends Equatable {
  final double currentScore; // 0.0 to 1.0
  final double averageScore; // 0.0 to 1.0
  final String status; // 'focused', 'distracted', 'idle'
  final DateTime timestamp;
  final bool faceDetected;
  final Map<String, dynamic>? additionalMetrics;

  const AttentionData({
    required this.currentScore,
    required this.averageScore,
    required this.status,
    required this.timestamp,
    this.faceDetected = false,
    this.additionalMetrics,
  });

  /// Create initial state
  factory AttentionData.initial() {
    return AttentionData(
      currentScore: 0.0,
      averageScore: 0.0,
      status: 'idle',
      timestamp: DateTime.now(),
      faceDetected: false,
    );
  }

  /// Determine status from score and threshold
  static String determineStatus({
    required double score,
    required double threshold,
    required bool faceDetected,
  }) {
    if (!faceDetected || score < 0.4) {
      return 'idle';
    } else if (score >= threshold) {
      return 'focused';
    } else {
      return 'distracted';
    }
  }

  AttentionData copyWith({
    double? currentScore,
    double? averageScore,
    String? status,
    DateTime? timestamp,
    bool? faceDetected,
    Map<String, dynamic>? additionalMetrics,
  }) {
    return AttentionData(
      currentScore: currentScore ?? this.currentScore,
      averageScore: averageScore ?? this.averageScore,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
      faceDetected: faceDetected ?? this.faceDetected,
      additionalMetrics: additionalMetrics ?? this.additionalMetrics,
    );
  }

  /// Check if user is focused
  bool get isFocused => status == 'focused';

  /// Check if user is distracted
  bool get isDistracted => status == 'distracted';

  /// Check if user is idle
  bool get isIdle => status == 'idle';

  /// Get current score percentage
  int get currentScorePercentage => (currentScore * 100).round();

  /// Get average score percentage
  int get averageScorePercentage => (averageScore * 100).round();

  @override
  List<Object?> get props => [
        currentScore,
        averageScore,
        status,
        timestamp,
        faceDetected,
        additionalMetrics,
      ];
}

/// Attention monitoring configuration
class AttentionConfig extends Equatable {
  final double threshold;
  final int updateIntervalMs;
  final bool enableFaceDetection;
  final bool enableGazeTracking;
  final int gradeLevel;

  const AttentionConfig({
    this.threshold = 0.75,
    this.updateIntervalMs = 1000,
    this.enableFaceDetection = true,
    this.enableGazeTracking = true,
    this.gradeLevel = 5,
  });

  /// Create config based on grade level
  factory AttentionConfig.forGradeLevel(int gradeLevel) {
    double threshold;
    if (gradeLevel >= 0 && gradeLevel <= 2) {
      threshold = 0.6; // Lenient
    } else if (gradeLevel >= 3 && gradeLevel <= 5) {
      threshold = 0.75; // Moderate
    } else {
      threshold = 0.85; // Strict
    }

    return AttentionConfig(
      threshold: threshold,
      gradeLevel: gradeLevel,
    );
  }

  AttentionConfig copyWith({
    double? threshold,
    int? updateIntervalMs,
    bool? enableFaceDetection,
    bool? enableGazeTracking,
    int? gradeLevel,
  }) {
    return AttentionConfig(
      threshold: threshold ?? this.threshold,
      updateIntervalMs: updateIntervalMs ?? this.updateIntervalMs,
      enableFaceDetection: enableFaceDetection ?? this.enableFaceDetection,
      enableGazeTracking: enableGazeTracking ?? this.enableGazeTracking,
      gradeLevel: gradeLevel ?? this.gradeLevel,
    );
  }

  /// Convert to map for platform channel
  Map<String, dynamic> toMap() {
    return {
      'threshold': threshold,
      'updateIntervalMs': updateIntervalMs,
      'enableFaceDetection': enableFaceDetection,
      'enableGazeTracking': enableGazeTracking,
      'gradeLevel': gradeLevel,
    };
  }

  @override
  List<Object?> get props => [
        threshold,
        updateIntervalMs,
        enableFaceDetection,
        enableGazeTracking,
        gradeLevel,
      ];
}
