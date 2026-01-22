import 'package:equatable/equatable.dart';

/// User entity representing authenticated users
class User extends Equatable {
  final String id;
  final String email;
  final String name;
  final String? photoUrl;
  final bool isAnonymous;
  final bool emailVerified;
  final DateTime createdAt;
  final DateTime lastLoginAt;

  const User({
    required this.id,
    required this.email,
    required this.name,
    this.photoUrl,
    this.isAnonymous = false,
    this.emailVerified = false,
    required this.createdAt,
    required this.lastLoginAt,
  });

  User copyWith({
    String? id,
    String? email,
    String? name,
    String? photoUrl,
    bool? isAnonymous,
    bool? emailVerified,
    DateTime? createdAt,
    DateTime? lastLoginAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      emailVerified: emailVerified ?? this.emailVerified,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        name,
        photoUrl,
        isAnonymous,
        emailVerified,
        createdAt,
        lastLoginAt,
      ];

  @override
  String toString() {
    return 'User(id: $id, email: $email, name: $name, isAnonymous: $isAnonymous)';
  }
}
