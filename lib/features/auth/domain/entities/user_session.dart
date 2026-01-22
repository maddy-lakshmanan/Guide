import 'package:equatable/equatable.dart';

/// User session entity representing the current logged-in user state
class UserSession extends Equatable {
  final String? userId;
  final String? userName;
  final String selectedLanguage;
  final bool isLoggedIn;
  final String attentionStatus;
  final String activeNLUModel;

  const UserSession({
    this.userId,
    this.userName,
    this.selectedLanguage = 'en',
    this.isLoggedIn = false,
    this.attentionStatus = 'idle',
    this.activeNLUModel = 'voice_model_v2',
  });

  /// Initial/logged out state
  factory UserSession.initial() {
    return const UserSession();
  }

  /// Create session from user profile
  factory UserSession.fromProfile({
    required String userId,
    required String userName,
    required String preferredLanguage,
  }) {
    return UserSession(
      userId: userId,
      userName: userName,
      selectedLanguage: preferredLanguage,
      isLoggedIn: true,
      attentionStatus: 'idle',
      activeNLUModel: 'voice_model_v2',
    );
  }

  UserSession copyWith({
    String? userId,
    String? userName,
    String? selectedLanguage,
    bool? isLoggedIn,
    String? attentionStatus,
    String? activeNLUModel,
  }) {
    return UserSession(
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      attentionStatus: attentionStatus ?? this.attentionStatus,
      activeNLUModel: activeNLUModel ?? this.activeNLUModel,
    );
  }

  /// Check if user is focused
  bool get isFocused => attentionStatus == 'focused';

  /// Check if user is distracted
  bool get isDistracted => attentionStatus == 'distracted';

  /// Check if user is idle
  bool get isIdle => attentionStatus == 'idle';

  @override
  List<Object?> get props => [
        userId,
        userName,
        selectedLanguage,
        isLoggedIn,
        attentionStatus,
        activeNLUModel,
      ];
}
