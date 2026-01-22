import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user.dart';
import '../../../learning/domain/entities/lesson.dart';

/// Data source for Firestore operations
class FirestoreDataSource {
  final FirebaseFirestore _firestore;

  FirestoreDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // ==================== USER OPERATIONS ====================

  /// Save user profile to Firestore
  Future<void> saveUserProfile(User user) async {
    await _firestore.collection('users').doc(user.id).set({
      'email': user.email,
      'name': user.name,
      'photoUrl': user.photoUrl,
      'isAnonymous': user.isAnonymous,
      'emailVerified': user.emailVerified,
      'createdAt': Timestamp.fromDate(user.createdAt),
      'lastLoginAt': Timestamp.fromDate(user.lastLoginAt),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Get user profile from Firestore
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    if (!doc.exists) return null;
    
    final data = doc.data()!;
    data['id'] = doc.id;
    return data;
  }

  /// Stream of user profile updates
  Stream<Map<String, dynamic>?> watchUserProfile(String userId) {
    return _firestore.collection('users').doc(userId).snapshots().map((doc) {
      if (!doc.exists) return null;
      final data = doc.data()!;
      data['id'] = doc.id;
      return data;
    });
  }

  /// Update user profile
  Future<void> updateUserProfile(String userId, Map<String, dynamic> updates) async {
    updates['updatedAt'] = FieldValue.serverTimestamp();
    await _firestore.collection('users').doc(userId).update(updates);
  }

  /// Delete user profile
  Future<void> deleteUserProfile(String userId) async {
    await _firestore.collection('users').doc(userId).delete();
  }

  // ==================== LESSON PROGRESS OPERATIONS ====================

  /// Save lesson progress
  Future<void> saveLessonProgress(String userId, Lesson lesson) async {
    final progressRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('progress')
        .doc(lesson.id);

    await progressRef.set({
      'lessonId': lesson.id,
      'title': lesson.title,
      'subject': lesson.subject,
      'gradeLevel': lesson.gradeLevel,
      'difficulty': lesson.difficulty.name,
      'progress': lesson.progress,
      'isLocked': lesson.isLocked,
      'lastAccessedAt': lesson.lastAccessedAt != null
          ? Timestamp.fromDate(lesson.lastAccessedAt!)
          : null,
      'completedAt': lesson.completedAt != null
          ? Timestamp.fromDate(lesson.completedAt!)
          : null,
      'xpEarned': lesson.xpEarned,
      'quizScore': lesson.quizScore,
      'timeSpentMinutes': lesson.timeSpentMinutes,
      'tags': lesson.tags,
      'prerequisites': lesson.prerequisites,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Get lesson progress
  Future<Map<String, dynamic>?> getLessonProgress(
    String userId,
    String lessonId,
  ) async {
    final doc = await _firestore
        .collection('users')
        .doc(userId)
        .collection('progress')
        .doc(lessonId)
        .get();

    if (!doc.exists) return null;
    
    final data = doc.data()!;
    data['id'] = doc.id;
    return data;
  }

  /// Get all lesson progress for user
  Future<List<Map<String, dynamic>>> getAllLessonProgress(String userId) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('progress')
        .orderBy('lastAccessedAt', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();
  }

  /// Stream of lesson progress updates
  Stream<List<Map<String, dynamic>>> watchLessonProgress(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('progress')
        .orderBy('lastAccessedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  /// Update lesson progress
  Future<void> updateLessonProgress(
    String userId,
    String lessonId,
    Map<String, dynamic> updates,
  ) async {
    updates['updatedAt'] = FieldValue.serverTimestamp();
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('progress')
        .doc(lessonId)
        .update(updates);
  }

  /// Delete lesson progress
  Future<void> deleteLessonProgress(String userId, String lessonId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('progress')
        .doc(lessonId)
        .delete();
  }

  // ==================== ATTENTION LOG OPERATIONS ====================

  /// Save attention log entry
  Future<void> saveAttentionLog(
    String userId,
    Map<String, dynamic> logEntry,
  ) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('attention_logs')
        .add({
      ...logEntry,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  /// Get attention logs for date range
  Future<List<Map<String, dynamic>>> getAttentionLogs(
    String userId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    Query query = _firestore
        .collection('users')
        .doc(userId)
        .collection('attention_logs');

    if (startDate != null) {
      query = query.where('timestamp',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startDate));
    }
    if (endDate != null) {
      query = query.where('timestamp',
          isLessThanOrEqualTo: Timestamp.fromDate(endDate));
    }

    final snapshot = await query.orderBy('timestamp', descending: true).get();

    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      data['id'] = doc.id;
      return data;
    }).toList();
  }

  /// Stream of attention logs
  Stream<List<Map<String, dynamic>>> watchAttentionLogs(
    String userId, {
    int limit = 100,
  }) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('attention_logs')
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  /// Delete attention logs older than date
  Future<void> deleteOldAttentionLogs(
    String userId,
    DateTime beforeDate,
  ) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('attention_logs')
        .where('timestamp', isLessThan: Timestamp.fromDate(beforeDate))
        .get();

    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // ==================== BATCH OPERATIONS ====================

  /// Batch write multiple operations
  Future<void> batchWrite(List<BatchOperation> operations) async {
    final batch = _firestore.batch();

    for (final op in operations) {
      switch (op.type) {
        case BatchOperationType.set:
          batch.set(op.reference, op.data!, SetOptions(merge: op.merge));
          break;
        case BatchOperationType.update:
          batch.update(op.reference, op.data!);
          break;
        case BatchOperationType.delete:
          batch.delete(op.reference);
          break;
      }
    }

    await batch.commit();
  }

  // ==================== OFFLINE PERSISTENCE ====================

  /// Enable offline persistence
  Future<void> enableOfflinePersistence() async {
    await _firestore.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  }

  /// Clear offline cache
  Future<void> clearOfflineCache() async {
    await _firestore.clearPersistence();
  }
}

/// Batch operation type
enum BatchOperationType {
  set,
  update,
  delete,
}

/// Batch operation
class BatchOperation {
  final BatchOperationType type;
  final DocumentReference reference;
  final Map<String, dynamic>? data;
  final bool merge;

  BatchOperation({
    required this.type,
    required this.reference,
    this.data,
    this.merge = true,
  });

  factory BatchOperation.set(
    DocumentReference reference,
    Map<String, dynamic> data, {
    bool merge = true,
  }) {
    return BatchOperation(
      type: BatchOperationType.set,
      reference: reference,
      data: data,
      merge: merge,
    );
  }

  factory BatchOperation.update(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) {
    return BatchOperation(
      type: BatchOperationType.update,
      reference: reference,
      data: data,
    );
  }

  factory BatchOperation.delete(DocumentReference reference) {
    return BatchOperation(
      type: BatchOperationType.delete,
      reference: reference,
    );
  }
}
