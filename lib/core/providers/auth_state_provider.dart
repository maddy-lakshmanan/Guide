import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../features/auth/domain/entities/user_profile.dart';
import '../constants/hive_constants.dart';

// Auth state model
class AuthState {
  final bool isAuthenticated;
  final UserProfile? currentUser;

  const AuthState({
    required this.isAuthenticated,
    this.currentUser,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    UserProfile? currentUser,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      currentUser: currentUser ?? this.currentUser,
    );
  }
}

// Auth state provider
final authStateProvider = StateNotifierProvider<AuthStateNotifier, AuthState>((ref) {
  return AuthStateNotifier();
});

class AuthStateNotifier extends StateNotifier<AuthState> {
  AuthStateNotifier() : super(const AuthState(isAuthenticated: false)) {
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    try {
      final box = await Hive.openBox(HiveConstants.appConfigBox);
      final lastUserId = box.get(HiveConstants.keyLastUserId);

      if (lastUserId != null) {
        final userBox = await Hive.openBox(HiveConstants.userProfilesBox);
        final userData = userBox.get(lastUserId);

        if (userData != null) {
          // Convert Hive data to UserProfile
          final user = UserProfile(
            id: userData['id'] as String,
            username: userData['username'] as String,
            displayName: userData['displayName'] as String,
            gradeLevel: userData['gradeLevel'] as int,
            avatarUrl: userData['avatarUrl'] as String?,
            isActive: userData['isActive'] as bool? ?? true,
            createdAt: DateTime.parse(userData['createdAt'] as String),
            lastLoginAt: userData['lastLoginAt'] != null
                ? DateTime.parse(userData['lastLoginAt'] as String)
                : null,
          );

          state = AuthState(
            isAuthenticated: true,
            currentUser: user,
          );
        }
      }
    } catch (e) {
      print('Error checking auth status: $e');
    }
  }

  Future<void> login(UserProfile user) async {
    try {
      final box = await Hive.openBox(HiveConstants.appConfigBox);
      await box.put(HiveConstants.keyLastUserId, user.id);

      state = AuthState(
        isAuthenticated: true,
        currentUser: user,
      );
    } catch (e) {
      print('Error during login: $e');
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      final box = await Hive.openBox(HiveConstants.appConfigBox);
      await box.delete(HiveConstants.keyLastUserId);

      state = const AuthState(isAuthenticated: false);
    } catch (e) {
      print('Error during logout: $e');
      rethrow;
    }
  }

  Future<void> updateUser(UserProfile user) async {
    state = state.copyWith(currentUser: user);
  }
}
