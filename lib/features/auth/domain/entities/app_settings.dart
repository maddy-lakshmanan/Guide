import 'package:equatable/equatable.dart';

/// App settings entity
class AppSettings extends Equatable {
  final String themeMode; // 'light', 'dark', 'system'
  final bool notificationsEnabled;
  final double audioVolume; // 0.0 to 1.0

  const AppSettings({
    this.themeMode = 'system',
    this.notificationsEnabled = true,
    this.audioVolume = 0.7,
  });

  /// Initial/default settings
  factory AppSettings.initial() {
    return const AppSettings();
  }

  AppSettings copyWith({
    String? themeMode,
    bool? notificationsEnabled,
    double? audioVolume,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      audioVolume: audioVolume ?? this.audioVolume,
    );
  }

  /// Check if dark mode is enabled
  bool get isDarkMode => themeMode == 'dark';

  /// Check if light mode is enabled
  bool get isLightMode => themeMode == 'light';

  /// Check if system theme is enabled
  bool get isSystemTheme => themeMode == 'system';

  /// Get volume percentage
  int get volumePercentage => (audioVolume * 100).round();

  /// Validate theme mode
  bool get isValidThemeMode {
    return themeMode == 'light' || themeMode == 'dark' || themeMode == 'system';
  }

  /// Validate audio volume
  bool get isValidVolume {
    return audioVolume >= 0.0 && audioVolume <= 1.0;
  }

  @override
  List<Object?> get props => [themeMode, notificationsEnabled, audioVolume];
}
