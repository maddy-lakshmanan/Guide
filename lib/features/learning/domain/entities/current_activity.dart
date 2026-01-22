import 'package:equatable/equatable.dart';

/// Current activity entity representing the user's ongoing lesson/activity
class CurrentActivity extends Equatable {
  final String? lessonId;
  final String contentType;
  final double progress; // 0.0 to 1.0

  const CurrentActivity({
    this.lessonId,
    this.contentType = 'text',
    this.progress = 0.0,
  });

  /// Initial state (no activity)
  factory CurrentActivity.initial() {
    return const CurrentActivity();
  }

  /// Start new activity
  factory CurrentActivity.start({
    required String lessonId,
    required String contentType,
  }) {
    return CurrentActivity(
      lessonId: lessonId,
      contentType: contentType,
      progress: 0.0,
    );
  }

  CurrentActivity copyWith({
    String? lessonId,
    String? contentType,
    double? progress,
  }) {
    return CurrentActivity(
      lessonId: lessonId ?? this.lessonId,
      contentType: contentType ?? this.contentType,
      progress: progress ?? this.progress,
    );
  }

  /// Check if activity is in progress
  bool get hasActiveLesson => lessonId != null && lessonId!.isNotEmpty;

  /// Check if activity is completed
  bool get isCompleted => progress >= 1.0;

  /// Get progress percentage
  int get progressPercentage => (progress * 100).round();

  /// Check if content is video
  bool get isVideo => contentType == 'video';

  /// Check if content is quiz
  bool get isQuiz => contentType == 'quiz';

  /// Check if content is game
  bool get isGame => contentType == 'game';

  /// Check if content is text
  bool get isText => contentType == 'text';

  @override
  List<Object?> get props => [lessonId, contentType, progress];
}
