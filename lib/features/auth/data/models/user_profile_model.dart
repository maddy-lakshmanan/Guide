import 'package:hive/hive.dart';
import '../../domain/entities/user_profile.dart';

part 'user_profile_model.g.dart';

@HiveType(typeId: 0)
class UserProfileModel extends HiveObject {
  @HiveField(0)
  final String userId;

  @HiveField(1)
  final String userName;

  @HiveField(2)
  final String dateOfBirth;

  @HiveField(3)
  final int gradeLevel;

  @HiveField(4)
  final String preferredLanguage;

  @HiveField(5)
  final List<String> learningGoals;

  UserProfileModel({
    required this.userId,
    required this.userName,
    required this.dateOfBirth,
    required this.gradeLevel,
    required this.preferredLanguage,
    required this.learningGoals,
  });

  /// Create a copy with updated fields
  UserProfileModel copyWith({
    String? userId,
    String? userName,
    String? dateOfBirth,
    int? gradeLevel,
    String? preferredLanguage,
    List<String>? learningGoals,
  }) {
    return UserProfileModel(
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gradeLevel: gradeLevel ?? this.gradeLevel,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      learningGoals: learningGoals ?? this.learningGoals,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userName': userName,
      'dateOfBirth': dateOfBirth,
      'gradeLevel': gradeLevel,
      'preferredLanguage': preferredLanguage,
      'learningGoals': learningGoals,
    };
  }

  /// Create from JSON
  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      dateOfBirth: json['dateOfBirth'] as String,
      gradeLevel: json['gradeLevel'] as int,
      preferredLanguage: json['preferredLanguage'] as String,
      learningGoals: (json['learningGoals'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );
  }

  /// Convert to domain entity
  UserProfile toEntity() {
    return UserProfile(
      userId: userId,
      userName: userName,
      dateOfBirth: dateOfBirth,
      gradeLevel: gradeLevel,
      preferredLanguage: preferredLanguage,
      learningGoals: learningGoals,
    );
  }

  /// Create from domain entity
  factory UserProfileModel.fromEntity(UserProfile entity) {
    return UserProfileModel(
      userId: entity.userId,
      userName: entity.userName,
      dateOfBirth: entity.dateOfBirth,
      gradeLevel: entity.gradeLevel,
      preferredLanguage: entity.preferredLanguage,
      learningGoals: entity.learningGoals,
    );
  }
}
