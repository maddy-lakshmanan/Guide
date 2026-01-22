import 'dart:convert';
import '../../domain/entities/attention_data.dart';
import '../../../../core/error/exceptions.dart';

/// Local data source for attention monitoring data
/// 
/// This implementation uses in-memory storage.
/// For production, consider using Hive or SQLite for persistence.
class AttentionLocalDataSource {
  final List<AttentionData> _attentionData = [];

  /// Save attention data point
  void saveAttentionData(AttentionData data) {
    try {
      _attentionData.add(data);
    } catch (e) {
      throw CacheException(message: 'Failed to save attention data: $e');
    }
  }

  /// Get attention data for a specific session
  List<AttentionData> getSessionAttentionData(String sessionId) {
    return _attentionData
        .where((data) => data.sessionId == sessionId)
        .toList();
  }

  /// Get attention data for a user within a date range
  List<AttentionData> getAttentionDataByDateRange({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return _attentionData.where((data) {
      final timestamp = DateTime.parse(data.timestamp);
      return data.userId == userId &&
          timestamp.isAfter(startDate) &&
          timestamp.isBefore(endDate);
    }).toList();
  }

  /// Get recent attention history
  List<AttentionData> getRecentAttentionHistory({
    required String userId,
    int limit = 100,
  }) {
    final userdata = _attentionData
        .where((data) => data.userId == userId)
        .toList();
    
    // Sort by timestamp descending (most recent first)
    userdata.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    
    // Return limited results
    return userdata.take(limit).toList();
  }

  /// Delete attention data for a session
  int deleteSessionData(String sessionId) {
    final initialLength = _attentionData.length;
    _attentionData.removeWhere((data) => data.sessionId == sessionId);
    return initialLength - _attentionData.length;
  }

  /// Delete all attention data for a user
  int deleteUserAttentionData(String userId) {
    final initialLength = _attentionData.length;
    _attentionData.removeWhere((data) => data.userId == userId);
    return initialLength - _attentionData.length;
  }

  /// Calculate attention statistics
  Map<String, dynamic> calculateStatistics({
    required String userId,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    List<AttentionData> data;

    if (startDate != null && endDate != null) {
      data = getAttentionDataByDateRange(
        userId: userId,
        startDate: startDate,
        endDate: endDate,
      );
    } else {
      data = _attentionData.where((d) => d.userId == userId).toList();
    }

    if (data.isEmpty) {
      return {
        'averageScore': 0.0,
        'totalSessions': 0,
        'totalDuration': Duration.zero,
        'focusedPercentage': 0.0,
        'distractedPercentage': 0.0,
        'idlePercentage': 0.0,
      };
    }

    // Calculate averages
    final avgScore = data.fold<double>(
          0.0,
          (sum, d) => sum + d.attentionScore,
        ) /
        data.length;

    // Count sessions
    final sessions = data.map((d) => d.sessionId).toSet().length;

    // Calculate duration (approximate)
    final duration = Duration(seconds: data.length * 1); // Assuming 1s intervals

    // Count statuses
    final focusedCount =
        data.where((d) => d.attentionScore >= 0.7).length;
    final distractedCount = data
        .where((d) => d.attentionScore >= 0.3 && d.attentionScore < 0.7)
        .length;
    final idleCount = data.where((d) => d.attentionScore < 0.3).length;

    final total = data.length;

    return {
      'averageScore': avgScore,
      'totalSessions': sessions,
      'totalDuration': duration,
      'focusedPercentage': (focusedCount / total) * 100,
      'distractedPercentage': (distractedCount / total) * 100,
      'idlePercentage': (idleCount / total) * 100,
    };
  }

  /// Export data as JSON string
  String exportAsJson(List<AttentionData> data) {
    try {
      final jsonList = data
          .map((d) => {
                'userId': d.userId,
                'sessionId': d.sessionId,
                'timestamp': d.timestamp,
                'attentionScore': d.attentionScore,
                'faceDetected': d.faceDetected,
                'gazeDirection': d.gazeDirection,
                'headPose': d.headPose,
              })
          .toList();
      return jsonEncode(jsonList);
    } catch (e) {
      throw CacheException(message: 'Failed to export as JSON: $e');
    }
  }

  /// Export data as CSV string
  String exportAsCsv(List<AttentionData> data) {
    try {
      final buffer = StringBuffer();
      // Header
      buffer.writeln(
          'userId,sessionId,timestamp,attentionScore,faceDetected,gazeDirection,headPose');

      // Data rows
      for (final d in data) {
        buffer.writeln(
            '${d.userId},${d.sessionId},${d.timestamp},${d.attentionScore},${d.faceDetected},${d.gazeDirection},${d.headPose}');
      }

      return buffer.toString();
    } catch (e) {
      throw CacheException(message: 'Failed to export as CSV: $e');
    }
  }

  /// Clear all data (for testing)
  void clearAll() {
    _attentionData.clear();
  }
}
