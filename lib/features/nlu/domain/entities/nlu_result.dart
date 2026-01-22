import 'package:equatable/equatable.dart';

/// NLU processing result entity
class NLUResult extends Equatable {
  final String intent;
  final double confidence; // 0.0 to 1.0
  final Map<String, dynamic>? entities;
  final String? response;
  final DateTime timestamp;

  const NLUResult({
    required this.intent,
    required this.confidence,
    this.entities,
    this.response,
    required this.timestamp,
  });

  /// Create initial/empty result
  factory NLUResult.empty() {
    return NLUResult(
      intent: 'unknown',
      confidence: 0.0,
      timestamp: DateTime.now(),
    );
  }

  NLUResult copyWith({
    String? intent,
    double? confidence,
    Map<String, dynamic>? entities,
    String? response,
    DateTime? timestamp,
  }) {
    return NLUResult(
      intent: intent ?? this.intent,
      confidence: confidence ?? this.confidence,
      entities: entities ?? this.entities,
      response: response ?? this.response,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  /// Check if confidence is above threshold
  bool isConfidentAbove(double threshold) {
    return confidence >= threshold;
  }

  /// Get confidence percentage
  int get confidencePercentage => (confidence * 100).round();

  /// Check if result has valid intent
  bool get hasValidIntent => intent.isNotEmpty && intent != 'unknown';

  /// Check if result has entities
  bool get hasEntities => entities != null && entities!.isNotEmpty;

  @override
  List<Object?> get props => [intent, confidence, entities, response, timestamp];
}

/// NLU configuration
class NLUConfig extends Equatable {
  final String model; // 'text_model_v1', 'voice_model_v2'
  final String language; // 'en', 'es', 'fr'
  final double confidenceThreshold;
  final bool enableVoice;
  final bool enableText;

  const NLUConfig({
    this.model = 'voice_model_v2',
    this.language = 'en',
    this.confidenceThreshold = 0.7,
    this.enableVoice = true,
    this.enableText = true,
  });

  /// Create config for text-only processing
  factory NLUConfig.textOnly(String language) {
    return NLUConfig(
      model: 'text_model_v1',
      language: language,
      enableVoice: false,
      enableText: true,
    );
  }

  /// Create config for voice-only processing
  factory NLUConfig.voiceOnly(String language) {
    return NLUConfig(
      model: 'voice_model_v2',
      language: language,
      enableVoice: true,
      enableText: false,
    );
  }

  NLUConfig copyWith({
    String? model,
    String? language,
    double? confidenceThreshold,
    bool? enableVoice,
    bool? enableText,
  }) {
    return NLUConfig(
      model: model ?? this.model,
      language: language ?? this.language,
      confidenceThreshold: confidenceThreshold ?? this.confidenceThreshold,
      enableVoice: enableVoice ?? this.enableVoice,
      enableText: enableText ?? this.enableText,
    );
  }

  /// Convert to map for platform channel
  Map<String, dynamic> toMap() {
    return {
      'model': model,
      'language': language,
      'confidenceThreshold': confidenceThreshold,
      'enableVoice': enableVoice,
      'enableText': enableText,
    };
  }

  /// Check if voice is enabled
  bool get isVoiceEnabled => enableVoice;

  /// Check if text is enabled
  bool get isTextEnabled => enableText;

  @override
  List<Object?> get props => [
        model,
        language,
        confidenceThreshold,
        enableVoice,
        enableText,
      ];
}
