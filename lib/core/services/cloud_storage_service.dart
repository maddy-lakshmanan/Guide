import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as path;

/// Data source for Firebase Cloud Storage operations
class CloudStorageDataSource {
  final FirebaseStorage _storage;

  CloudStorageDataSource({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  // ==================== USER AVATARS ====================

  /// Upload user avatar
  Future<String> uploadUserAvatar(String userId, File file) async {
    final ext = path.extension(file.path);
    final ref = _storage.ref().child('users/$userId/avatar$ext');
    
    await ref.putFile(
      file,
      SettableMetadata(
        contentType: 'image/${ext.replaceAll('.', '')}',
        customMetadata: {
          'userId': userId,
          'uploadedAt': DateTime.now().toIso8601String(),
        },
      ),
    );

    return await ref.getDownloadURL();
  }

  /// Delete user avatar
  Future<void> deleteUserAvatar(String userId) async {
    final listResult = await _storage.ref().child('users/$userId').listAll();
    
    for (final item in listResult.items) {
      if (item.name.startsWith('avatar')) {
        await item.delete();
      }
    }
  }

  // ==================== LESSON CONTENT ====================

  /// Upload lesson content (videos, PDFs, etc.)
  Future<String> uploadLessonContent(
    String lessonId,
    File file, {
    String? customName,
    void Function(double progress)? onProgress,
  }) async {
    final fileName = customName ?? path.basename(file.path);
    final ref = _storage.ref().child('lessons/$lessonId/content/$fileName');

    final uploadTask = ref.putFile(file);

    // Track upload progress
    if (onProgress != null) {
      uploadTask.snapshotEvents.listen((snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;
        onProgress(progress);
      });
    }

    await uploadTask;
    return await ref.getDownloadURL();
  }

  /// Download lesson content
  Future<File> downloadLessonContent(
    String lessonId,
    String fileName,
    String localPath, {
    void Function(double progress)? onProgress,
  }) async {
    final ref = _storage.ref().child('lessons/$lessonId/content/$fileName');
    final file = File(localPath);

    final downloadTask = ref.writeToFile(file);

    // Track download progress
    if (onProgress != null) {
      downloadTask.snapshotEvents.listen((snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;
        onProgress(progress);
      });
    }

    await downloadTask;
    return file;
  }

  /// Get lesson content URL
  Future<String> getLessonContentUrl(String lessonId, String fileName) async {
    final ref = _storage.ref().child('lessons/$lessonId/content/$fileName');
    return await ref.getDownloadURL();
  }

  /// List all content files for a lesson
  Future<List<String>> listLessonContent(String lessonId) async {
    final listResult = await _storage
        .ref()
        .child('lessons/$lessonId/content')
        .listAll();

    return listResult.items.map((item) => item.name).toList();
  }

  /// Delete lesson content file
  Future<void> deleteLessonContent(String lessonId, String fileName) async {
    final ref = _storage.ref().child('lessons/$lessonId/content/$fileName');
    await ref.delete();
  }

  /// Delete all lesson content
  Future<void> deleteAllLessonContent(String lessonId) async {
    final listResult = await _storage
        .ref()
        .child('lessons/$lessonId/content')
        .listAll();

    for (final item in listResult.items) {
      await item.delete();
    }
  }

  // ==================== EXPORT FILES ====================

  /// Upload export file (progress reports, data exports, etc.)
  Future<String> uploadExportFile(
    String userId,
    File file,
    String fileName,
  ) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final ref = _storage
        .ref()
        .child('exports/$userId/${timestamp}_$fileName');

    await ref.putFile(
      file,
      SettableMetadata(
        customMetadata: {
          'userId': userId,
          'exportedAt': DateTime.now().toIso8601String(),
        },
      ),
    );

    return await ref.getDownloadURL();
  }

  /// List user export files
  Future<List<ExportFileInfo>> listUserExports(String userId) async {
    final listResult = await _storage.ref().child('exports/$userId').listAll();

    final exports = <ExportFileInfo>[];
    for (final item in listResult.items) {
      final metadata = await item.getMetadata();
      exports.add(ExportFileInfo(
        name: item.name,
        fullPath: item.fullPath,
        size: metadata.size ?? 0,
        createdAt: metadata.timeCreated ?? DateTime.now(),
        downloadUrl: await item.getDownloadURL(),
      ));
    }

    return exports..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Delete export file
  Future<void> deleteExportFile(String fullPath) async {
    final ref = _storage.ref().child(fullPath);
    await ref.delete();
  }

  /// Delete old export files (older than days)
  Future<void> deleteOldExports(String userId, int olderThanDays) async {
    final listResult = await _storage.ref().child('exports/$userId').listAll();
    final cutoffDate = DateTime.now().subtract(Duration(days: olderThanDays));

    for (final item in listResult.items) {
      final metadata = await item.getMetadata();
      if (metadata.timeCreated != null &&
          metadata.timeCreated!.isBefore(cutoffDate)) {
        await item.delete();
      }
    }
  }

  // ==================== GENERAL OPERATIONS ====================

  /// Get file metadata
  Future<FullMetadata> getFileMetadata(String fullPath) async {
    final ref = _storage.ref().child(fullPath);
    return await ref.getMetadata();
  }

  /// Update file metadata
  Future<void> updateFileMetadata(
    String fullPath,
    Map<String, String> customMetadata,
  ) async {
    final ref = _storage.ref().child(fullPath);
    await ref.updateMetadata(
      SettableMetadata(customMetadata: customMetadata),
    );
  }

  /// Check if file exists
  Future<bool> fileExists(String fullPath) async {
    try {
      final ref = _storage.ref().child(fullPath);
      await ref.getMetadata();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get storage usage for user
  Future<int> getUserStorageUsage(String userId) async {
    int totalSize = 0;

    // Calculate avatar size
    final avatarList = await _storage.ref().child('users/$userId').listAll();
    for (final item in avatarList.items) {
      final metadata = await item.getMetadata();
      totalSize += metadata.size ?? 0;
    }

    // Calculate export files size
    final exportsList = await _storage.ref().child('exports/$userId').listAll();
    for (final item in exportsList.items) {
      final metadata = await item.getMetadata();
      totalSize += metadata.size ?? 0;
    }

    return totalSize;
  }

  /// Delete all user data
  Future<void> deleteAllUserData(String userId) async {
    // Delete avatars
    await deleteUserAvatar(userId);

    // Delete exports
    final exportsList = await _storage.ref().child('exports/$userId').listAll();
    for (final item in exportsList.items) {
      await item.delete();
    }
  }
}

/// Export file information
class ExportFileInfo {
  final String name;
  final String fullPath;
  final int size;
  final DateTime createdAt;
  final String downloadUrl;

  ExportFileInfo({
    required this.name,
    required this.fullPath,
    required this.size,
    required this.createdAt,
    required this.downloadUrl,
  });

  String get sizeInMB => (size / (1024 * 1024)).toStringAsFixed(2);
}
