import 'package:flutter/material.dart';
import 'package:equatable/equatable.dart';
import '../utils/logger.dart';
import '../error/failures.dart';
import 'package:dartz/dartz.dart';

/// Service for accessibility features
class AccessibilityService {
  final AppLogger _logger = AppLogger();

  // ==================== SCREEN READER ====================

  /// Announce message to screen reader
  void announceToScreenReader(
    BuildContext context,
    String message, {
    Assertiveness assertiveness = Assertiveness.polite,
  }) {
    SemanticsService.announce(
      message,
      _getTextDirection(context),
      assertiveness: assertiveness == Assertiveness.assertive
          ? Assertiveness.assertive
          : Assertiveness.polite,
    );
    _logger.debug('Screen reader announcement: $message');
  }

  /// Create semantic label for widget
  String createSemanticLabel({
    required String element,
    String? value,
    String? hint,
    String? state,
  }) {
    final parts = <String>[element];
    if (value != null) parts.add(value);
    if (state != null) parts.add(state);
    if (hint != null) parts.add(hint);
    return parts.join(', ');
  }

  /// Get screen reader instructions for lesson
  String getLessonInstructions(String lessonType) {
    switch (lessonType) {
      case 'video':
        return 'Video lesson. Use play button to start, pause to stop. '
            'Progress bar shows current position.';
      case 'quiz':
        return 'Quiz lesson. Listen to question, then select your answer. '
            'Submit button when ready.';
      case 'text':
        return 'Text lesson. Content will be read aloud. '
            'Swipe to navigate sections.';
      default:
        return 'Interactive lesson. Follow audio instructions.';
    }
  }

  // ==================== HIGH CONTRAST MODE ====================

  /// Get high contrast theme
  ThemeData getHighContrastTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    return ThemeData(
      brightness: brightness,
      primaryColor: isDark ? Colors.white : Colors.black,
      scaffoldBackgroundColor: isDark ? Colors.black : Colors.white,
      cardColor: isDark ? Colors.grey[900] : Colors.grey[100],
      textTheme: TextTheme(
        displayLarge: TextStyle(
          color: isDark ? Colors.white : Colors.black,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
        bodyLarge: TextStyle(
          color: isDark ? Colors.white : Colors.black,
          fontSize: 18,
        ),
      ),
      colorScheme: isDark
          ? const ColorScheme.dark(
              primary: Colors.white,
              secondary: Colors.yellow,
              surface: Colors.black,
              error: Colors.red,
            )
          : const ColorScheme.light(
              primary: Colors.black,
              secondary: Colors.blue,
              surface: Colors.white,
              error: Colors.red,
            ),
    );
  }

  /// Apply high contrast to color
  Color applyHighContrast(
    Color color,
    Brightness brightness, {
    double contrastRatio = 7.0,
  }) {
    final isDark = brightness == Brightness.dark;
    final targetLuminance = isDark ? 1.0 : 0.0;

    // Calculate and adjust luminance for target contrast ratio
    return _adjustColorLuminance(color, targetLuminance, contrastRatio);
  }

  // ==================== FONT SCALING ====================

  /// Get scaled text style
  TextStyle getScaledTextStyle(
    TextStyle baseStyle,
    double scaleFactor,
  ) {
    return baseStyle.copyWith(
      fontSize: (baseStyle.fontSize ?? 14.0) * scaleFactor,
      height: (baseStyle.height ?? 1.2) * (1.0 + (scaleFactor - 1.0) * 0.5),
    );
  }

  /// Get recommended font scale
  double getRecommendedFontScale(AccessibilitySettings settings) {
    switch (settings.fontSizePreference) {
      case FontSizePreference.small:
        return 0.85;
      case FontSizePreference.normal:
        return 1.0;
      case FontSizePreference.large:
        return 1.3;
      case FontSizePreference.extraLarge:
        return 1.6;
      case FontSizePreference.huge:
        return 2.0;
    }
  }

  /// Validate minimum touch target size
  bool validateTouchTargetSize(Size size) {
    const minSize = 48.0; // WCAG 2.1 AAA: 44x44, iOS: 44x44, Material: 48x48
    return size.width >= minSize && size.height >= minSize;
  }

  // ==================== KEYBOARD NAVIGATION ====================

  /// Get keyboard shortcuts for lesson
  Map<String, String> getLessonKeyboardShortcuts(String lessonType) {
    final common = {
      'Space': 'Play/Pause',
      'Escape': 'Exit lesson',
      'Tab': 'Next element',
      'Shift+Tab': 'Previous element',
    };

    switch (lessonType) {
      case 'video':
        return {
          ...common,
          'Arrow Left': 'Rewind 5 seconds',
          'Arrow Right': 'Forward 5 seconds',
          'Arrow Up': 'Volume up',
          'Arrow Down': 'Volume down',
          'F': 'Toggle fullscreen',
          'M': 'Mute/Unmute',
          'C': 'Toggle captions',
        };
      case 'quiz':
        return {
          ...common,
          '1-4': 'Select answer',
          'Enter': 'Submit answer',
          'N': 'Next question',
        };
      default:
        return common;
    }
  }

  /// Check if keyboard navigation is enabled
  bool isKeyboardNavigationEnabled(BuildContext context) {
    return MediaQuery.of(context).accessibleNavigation;
  }

  // ==================== CLOSED CAPTIONS ====================

  /// Format caption text
  String formatCaption({
    required String text,
    String? speaker,
    CaptionStyle? style,
  }) {
    final buffer = StringBuffer();

    if (speaker != null) {
      buffer.write('[$speaker] ');
    }

    buffer.write(text);

    if (style != null) {
      switch (style) {
        case CaptionStyle.sound:
          return '♪ $text ♪';
        case CaptionStyle.emphasis:
          return text.toUpperCase();
        case CaptionStyle.whisper:
          return '($text)';
        default:
          break;
      }
    }

    return buffer.toString();
  }

  /// Get caption preferences
  CaptionPreferences getDefaultCaptionPreferences() {
    return CaptionPreferences(
      enabled: true,
      fontSize: 16.0,
      backgroundColor: Colors.black.withOpacity(0.8),
      textColor: Colors.white,
      fontFamily: 'Roboto',
      position: CaptionPosition.bottom,
    );
  }

  // ==================== MOTION & ANIMATION ====================

  /// Get animation duration based on preferences
  Duration getAnimationDuration(
    Duration baseDuration,
    AccessibilitySettings settings,
  ) {
    if (settings.reduceMotion) {
      return Duration.zero;
    }

    switch (settings.animationSpeed) {
      case AnimationSpeed.slow:
        return baseDuration * 1.5;
      case AnimationSpeed.normal:
        return baseDuration;
      case AnimationSpeed.fast:
        return baseDuration * 0.5;
      case AnimationSpeed.none:
        return Duration.zero;
    }
  }

  /// Should use reduced motion
  bool shouldReduceMotion(BuildContext context) {
    return MediaQuery.of(context).disableAnimations;
  }

  // ==================== COLOR BLINDNESS ====================

  /// Apply color blindness filter
  Color applyColorBlindnessFilter(
    Color color,
    ColorBlindnessType type,
  ) {
    switch (type) {
      case ColorBlindnessType.none:
        return color;
      case ColorBlindnessType.protanopia:
        return _protanopiaFilter(color);
      case ColorBlindnessType.deuteranopia:
        return _deuteranopiaFilter(color);
      case ColorBlindnessType.tritanopia:
        return _tritanopiaFilter(color);
    }
  }

  // ==================== HELPER METHODS ====================

  TextDirection _getTextDirection(BuildContext context) {
    return Directionality.of(context);
  }

  Color _adjustColorLuminance(
    Color color,
    double targetLuminance,
    double contrastRatio,
  ) {
    // Simplified luminance adjustment
    final currentLuminance = color.computeLuminance();
    final difference = (targetLuminance - currentLuminance) * contrastRatio;

    return Color.fromARGB(
      color.alpha,
      (color.red + difference * 255).clamp(0, 255).toInt(),
      (color.green + difference * 255).clamp(0, 255).toInt(),
      (color.blue + difference * 255).clamp(0, 255).toInt(),
    );
  }

  Color _protanopiaFilter(Color color) {
    // Red-blind (simplified simulation)
    return Color.fromARGB(
      color.alpha,
      (color.red * 0.56667 + color.green * 0.43333).toInt(),
      (color.red * 0.55833 + color.green * 0.44167).toInt(),
      color.blue,
    );
  }

  Color _deuteranopiaFilter(Color color) {
    // Green-blind (simplified simulation)
    return Color.fromARGB(
      color.alpha,
      (color.red * 0.625 + color.green * 0.375).toInt(),
      (color.red * 0.7 + color.green * 0.3).toInt(),
      color.blue,
    );
  }

  Color _tritanopiaFilter(Color color) {
    // Blue-blind (simplified simulation)
    return Color.fromARGB(
      color.alpha,
      color.red,
      (color.green * 0.95 + color.blue * 0.05).toInt(),
      (color.green * 0.433 + color.blue * 0.567).toInt(),
    );
  }
}

// ==================== ENUMS ====================

enum Assertiveness { polite, assertive }
enum FontSizePreference { small, normal, large, extraLarge, huge }
enum AnimationSpeed { none, slow, normal, fast }
enum CaptionPosition { top, middle, bottom }
enum CaptionStyle { normal, sound, emphasis, whisper }
enum ColorBlindnessType { none, protanopia, deuteranopia, tritanopia }

// ==================== MODELS ====================

/// Accessibility settings
class AccessibilitySettings extends Equatable {
  final bool screenReaderEnabled;
  final bool highContrastMode;
  final FontSizePreference fontSizePreference;
  final bool reduceMotion;
  final AnimationSpeed animationSpeed;
  final bool keyboardNavigationEnabled;
  final bool captionsEnabled;
  final ColorBlindnessType colorBlindnessType;

  const AccessibilitySettings({
    this.screenReaderEnabled = false,
    this.highContrastMode = false,
    this.fontSizePreference = FontSizePreference.normal,
    this.reduceMotion = false,
    this.animationSpeed = AnimationSpeed.normal,
    this.keyboardNavigationEnabled = false,
    this.captionsEnabled = false,
    this.colorBlindnessType = ColorBlindnessType.none,
  });

  AccessibilitySettings copyWith({
    bool? screenReaderEnabled,
    bool? highContrastMode,
    FontSizePreference? fontSizePreference,
    bool? reduceMotion,
    AnimationSpeed? animationSpeed,
    bool? keyboardNavigationEnabled,
    bool? captionsEnabled,
    ColorBlindnessType? colorBlindnessType,
  }) {
    return AccessibilitySettings(
      screenReaderEnabled: screenReaderEnabled ?? this.screenReaderEnabled,
      highContrastMode: highContrastMode ?? this.highContrastMode,
      fontSizePreference: fontSizePreference ?? this.fontSizePreference,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      animationSpeed: animationSpeed ?? this.animationSpeed,
      keyboardNavigationEnabled:
          keyboardNavigationEnabled ?? this.keyboardNavigationEnabled,
      captionsEnabled: captionsEnabled ?? this.captionsEnabled,
      colorBlindnessType: colorBlindnessType ?? this.colorBlindnessType,
    );
  }

  @override
  List<Object?> get props => [
        screenReaderEnabled,
        highContrastMode,
        fontSizePreference,
        reduceMotion,
        animationSpeed,
        keyboardNavigationEnabled,
        captionsEnabled,
        colorBlindnessType,
      ];
}

/// Caption preferences
class CaptionPreferences extends Equatable {
  final bool enabled;
  final double fontSize;
  final Color backgroundColor;
  final Color textColor;
  final String fontFamily;
  final CaptionPosition position;

  const CaptionPreferences({
    required this.enabled,
    required this.fontSize,
    required this.backgroundColor,
    required this.textColor,
    required this.fontFamily,
    required this.position,
  });

  @override
  List<Object?> get props => [
        enabled,
        fontSize,
        backgroundColor,
        textColor,
        fontFamily,
        position,
      ];
}
