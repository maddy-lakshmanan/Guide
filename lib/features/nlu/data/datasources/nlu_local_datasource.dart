import '../../domain/entities/nlu_result.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/platform/platform_channel_manager.dart';

/// Local data source for NLU operations
class NLULocalDataSource {
  final PlatformChannelManager platformChannelManager;
  final List<NLUResult> _commandHistory = [];

  NLULocalDataSource({required this.platformChannelManager});

  /// Process voice command via platform channel
  Future<NLUResult> processVoiceCommand({
    required String audioData,
    required String userId,
    String? sessionId,
  }) async {
    try {
      final result = await platformChannelManager.processVoiceCommand(audioData);
      
      final nluResult = NLUResult(
        command: result['recognizedText'] ?? '',
        intent: result['intent'] ?? 'unknown',
        confidence: (result['confidence'] ?? 0.0) as double,
        entities: (result['entities'] as Map<String, dynamic>?) ?? {},
        timestamp: DateTime.now().toIso8601String(),
        userId: userId,
        sessionId: sessionId,
      );

      // Save to history
      _commandHistory.add(nluResult);

      return nluResult;
    } catch (e) {
      throw NLUException(message: 'Failed to process voice command: $e');
    }
  }

  /// Process text input via platform channel
  Future<NLUResult> processTextInput({
    required String text,
    required String userId,
    String? sessionId,
  }) async {
    try {
      final result = await platformChannelManager.processTextInput(text);
      
      final nluResult = NLUResult(
        command: text,
        intent: result['intent'] ?? 'unknown',
        confidence: (result['confidence'] ?? 0.0) as double,
        entities: (result['entities'] as Map<String, dynamic>?) ?? {},
        timestamp: DateTime.now().toIso8601String(),
        userId: userId,
        sessionId: sessionId,
      );

      // Save to history
      _commandHistory.add(nluResult);

      return nluResult;
    } catch (e) {
      throw NLUException(message: 'Failed to process text input: $e');
    }
  }

  /// Save NLU result to history
  void saveNLUResult(NLUResult result) {
    try {
      _commandHistory.add(result);
    } catch (e) {
      throw CacheException(message: 'Failed to save NLU result: $e');
    }
  }

  /// Get command history for a user
  List<NLUResult> getCommandHistory({
    required String userId,
    int limit = 50,
  }) {
    final userHistory = _commandHistory
        .where((result) => result.userId == userId)
        .toList();

    // Sort by timestamp descending
    userHistory.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return userHistory.take(limit).toList();
  }

  /// Get command history for a session
  List<NLUResult> getSessionCommandHistory(String sessionId) {
    return _commandHistory
        .where((result) => result.sessionId == sessionId)
        .toList();
  }

  /// Delete command history for a user
  int deleteUserCommandHistory(String userId) {
    final initialLength = _commandHistory.length;
    _commandHistory.removeWhere((result) => result.userId == userId);
    return initialLength - _commandHistory.length;
  }

  /// Delete command history for a session
  int deleteSessionCommandHistory(String sessionId) {
    final initialLength = _commandHistory.length;
    _commandHistory.removeWhere((result) => result.sessionId == sessionId);
    return initialLength - _commandHistory.length;
  }

  /// Get model information
  Map<String, dynamic> getModelInfo() {
    return {
      'modelName': 'Guided NLU Basic',
      'modelVersion': '1.0.0',
      'supportedIntents': [
        'start_lesson',
        'pause_lesson',
        'resume_lesson',
        'repeat_question',
        'get_hint',
        'skip_section',
        'show_progress',
        'unknown',
      ],
      'lastUpdated': DateTime.now().toIso8601String(),
    };
  }

  /// Check if model is ready
  bool isModelReady() {
    // For now, always return true since we use platform channels
    // In production, this would check if ML models are loaded
    return true;
  }

  /// Clear all history (for testing)
  void clearAll() {
    _commandHistory.clear();
  }
}
