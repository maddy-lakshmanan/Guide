import 'package:equatable/equatable.dart';

/// Lesson entity representing a learning module
class Lesson extends Equatable {
  final String id;
  final String title;
  final String? description;
  final String? thumbnailUrl;
  final int durationMinutes;
  final String difficulty; // 'easy', 'medium', 'hard'
  final int xpReward;
  final List<String> tags;
  final String category;
  final int gradeLevel;
  final bool isLocked;
  final List<String>? prerequisites;
  final double? progress; // 0.0 to 1.0
  final DateTime? lastAccessedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Lesson({
    required this.id,
    required this.title,
    this.description,
    this.thumbnailUrl,
    required this.durationMinutes,
    required this.difficulty,
    required this.xpReward,
    required this.tags,
    required this.category,
    required this.gradeLevel,
    this.isLocked = false,
    this.prerequisites,
    this.progress,
    this.lastAccessedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  Lesson copyWith({
    String? id,
    String? title,
    String? description,
    String? thumbnailUrl,
    int? durationMinutes,
    String? difficulty,
    int? xpReward,
    List<String>? tags,
    String? category,
    int? gradeLevel,
    bool? isLocked,
    List<String>? prerequisites,
    double? progress,
    DateTime? lastAccessedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Lesson(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      difficulty: difficulty ?? this.difficulty,
      xpReward: xpReward ?? this.xpReward,
      tags: tags ?? this.tags,
      category: category ?? this.category,
      gradeLevel: gradeLevel ?? this.gradeLevel,
      isLocked: isLocked ?? this.isLocked,
      prerequisites: prerequisites ?? this.prerequisites,
      progress: progress ?? this.progress,
      lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        thumbnailUrl,
        durationMinutes,
        difficulty,
        xpReward,
        tags,
        category,
        gradeLevel,
        isLocked,
        prerequisites,
        progress,
        lastAccessedAt,
        createdAt,
        updatedAt,
      ];

  /// Check if lesson is completed
  bool get isCompleted => progress != null && progress! >= 1.0;

  /// Check if lesson is in progress
  bool get isInProgress => progress != null && progress! > 0.0 && progress! < 1.0;

  /// Check if lesson is new (never accessed)
  bool get isNew => lastAccessedAt == null;

  /// Get difficulty color
  String get difficultyColor {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return 'green';
      case 'medium':
        return 'orange';
      case 'hard':
        return 'red';
      default:
        return 'grey';
    }
  }

  /// Get estimated completion time in human-readable format
  String get estimatedTime {
    if (durationMinutes < 60) {
      return '$durationMinutes min';
    } else {
      final hours = durationMinutes ~/ 60;
      final minutes = durationMinutes % 60;
      if (minutes == 0) {
        return '${hours}h';
      }
      return '${hours}h ${minutes}m';
    }
  }
}
