import 'package:equatable/equatable.dart';

/// User profile entity (domain layer)
class UserProfile extends Equatable {
  final String userId;
  final String userName;
  final String dateOfBirth;
  final int gradeLevel;
  final String preferredLanguage;
  final List<String> learningGoals;

  const UserProfile({
    required this.userId,
    required this.userName,
    required this.dateOfBirth,
    required this.gradeLevel,
    required this.preferredLanguage,
    required this.learningGoals,
  });

  /// Get attention threshold based on grade level
  double get attentionThreshold {
    if (gradeLevel >= 0 && gradeLevel <= 2) {
      return 0.6; // Lenient for younger students
    } else if (gradeLevel >= 3 && gradeLevel <= 5) {
      return 0.75; // Moderate
    } else {
      return 0.85; // Strict for older students
    }
  }

  /// Check if user is in elementary school
  bool get isElementarySchool => gradeLevel >= 0 && gradeLevel <= 5;

  /// Check if user is in middle school
  bool get isMiddleSchool => gradeLevel >= 6 && gradeLevel <= 8;

  /// Check if user is in high school
  bool get isHighSchool => gradeLevel >= 9 && gradeLevel <= 12;

  UserProfile copyWith({
    String? userId,
    String? userName,
    String? dateOfBirth,
    int? gradeLevel,
    String? preferredLanguage,
    List<String>? learningGoals,
  }) {
    return UserProfile(
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gradeLevel: gradeLevel ?? this.gradeLevel,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      learningGoals: learningGoals ?? this.learningGoals,
    );
  }

  @override
  List<Object?> get props => [
        userId,
        userName,
        dateOfBirth,
        gradeLevel,
        preferredLanguage,
        learningGoals,
      ];
}
