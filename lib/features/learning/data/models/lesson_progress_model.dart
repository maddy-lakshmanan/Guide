import 'package:hive/hive.dart';

part 'lesson_progress_model.g.dart';

@HiveType(typeId: 1)
class LessonProgressModel extends HiveObject {
  @HiveField(0)
  final String progressId; // Composite: userId_lessonId

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final String lessonId;

  @HiveField(3)
  final String completionDate; // ISO 8601 format

  @HiveField(4)
  final int score; // 0-100

  @HiveField(5)
  final int attempts;

  LessonProgressModel({
    required this.progressId,
    required this.userId,
    required this.lessonId,
    required this.completionDate,
    required this.score,
    required this.attempts,
  });

  /// Create a copy with updated fields
  LessonProgressModel copyWith({
    String? progressId,
    String? userId,
    String? lessonId,
    String? completionDate,
    int? score,
    int? attempts,
  }) {
    return LessonProgressModel(
      progressId: progressId ?? this.progressId,
      userId: userId ?? this.userId,
      lessonId: lessonId ?? this.lessonId,
      completionDate: completionDate ?? this.completionDate,
      score: score ?? this.score,
      attempts: attempts ?? this.attempts,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'progressId': progressId,
      'userId': userId,
      'lessonId': lessonId,
      'completionDate': completionDate,
      'score': score,
      'attempts': attempts,
    };
  }

  /// Create from JSON
  factory LessonProgressModel.fromJson(Map<String, dynamic> json) {
    return LessonProgressModel(
      progressId: json['progressId'] as String,
      userId: json['userId'] as String,
      lessonId: json['lessonId'] as String,
      completionDate: json['completionDate'] as String,
      score: json['score'] as int,
      attempts: json['attempts'] as int,
    );
  }

  /// Create progress ID from userId and lessonId
  static String createProgressId(String userId, String lessonId) {
    return '${userId}_$lessonId';
  }
}
