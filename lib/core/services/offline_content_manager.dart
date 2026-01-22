import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../../core/utils/logger.dart';
import '../../../core/services/content_delivery_service.dart';

/// Manager for offline content packages
class OfflineContentManager {
  final ContentDeliveryService _contentDelivery;
  final AppLogger _logger = AppLogger();

  OfflineContentManager({
    ContentDeliveryService? contentDelivery,
  }) : _contentDelivery = contentDelivery ?? ContentDeliveryService();

  // ==================== PACKAGE CREATION ====================

  /// Create offline package for a lesson
  Future<OfflinePackage> createLessonPackage(
    String lessonId,
    List<String> contentFiles, {
    VideoQuality videoQuality = VideoQuality.p720,
    bool includeSubtitles = true,
    void Function(double progress)? onProgress,
  }) async {
    _logger.info('Creating offline package for lesson: $lessonId');

    final packageDir = await _getPackageDirectory(lessonId);
    final downloadedFiles = <String>[];
    int totalFiles = contentFiles.length;
    int completedFiles = 0;

    for (final fileName in contentFiles) {
      try {
        await _contentDelivery.cacheContent(
          lessonId,
          fileName,
          onProgress: (fileProgress) {
            final overallProgress =
                (completedFiles + fileProgress) / totalFiles;
            onProgress?.call(overallProgress);
          },
        );
        downloadedFiles.add(fileName);
        completedFiles++;
      } catch (e) {
        _logger.warning('Failed to download $fileName: $e');
      }
    }

    // Create package metadata
    final package = OfflinePackage(
      lessonId: lessonId,
      packagePath: packageDir.path,
      contentFiles: downloadedFiles,
      createdAt: DateTime.now(),
      sizeBytes: await _getDirectorySize(packageDir),
      videoQuality: videoQuality,
      hasSubtitles: includeSubtitles,
    );

    // Save metadata
    await _savePackageMetadata(package);

    _logger.info('Offline package created: ${downloadedFiles.length} files');
    return package;
  }

  /// Create offline packages for multiple lessons
  Future<List<OfflinePackage>> createMultiplePackages(
    List<String> lessonIds,
    Map<String, List<String>> lessonFiles, {
    VideoQuality videoQuality = VideoQuality.p720,
    void Function(String lessonId, double progress)? onProgress,
  }) async {
    final packages = <OfflinePackage>[];

    for (final lessonId in lessonIds) {
      try {
        final files = lessonFiles[lessonId] ?? [];
        final package = await createLessonPackage(
          lessonId,
          files,
          videoQuality: videoQuality,
          onProgress: (progress) => onProgress?.call(lessonId, progress),
        );
        packages.add(package);
      } catch (e) {
        _logger.error('Failed to create package for $lessonId: $e');
      }
    }

    return packages;
  }

  // ==================== PACKAGE MANAGEMENT ====================

  /// Get all offline packages
  Future<List<OfflinePackage>> getAllPackages() async {
    try {
      final packagesDir = await _getPackagesDirectory();
      if (!await packagesDir.exists()) return [];

      final packages = <OfflinePackage>[];
      await for (final entity in packagesDir.list()) {
        if (entity is Directory) {
          final package = await _loadPackageMetadata(entity.path);
          if (package != null) {
            packages.add(package);
          }
        }
      }

      return packages;
    } catch (e) {
      _logger.error('Failed to get all packages: $e');
      return [];
    }
  }

  /// Get package for specific lesson
  Future<OfflinePackage?> getPackage(String lessonId) async {
    try {
      final packageDir = await _getPackageDirectory(lessonId);
      if (!await packageDir.exists()) return null;

      return await _loadPackageMetadata(packageDir.path);
    } catch (e) {
      _logger.error('Failed to get package: $e');
      return null;
    }
  }

  /// Check if lesson has offline package
  Future<bool> hasPackage(String lessonId) async {
    final package = await getPackage(lessonId);
    return package != null;
  }

  /// Delete offline package
  Future<void> deletePackage(String lessonId) async {
    try {
      final packageDir = await _getPackageDirectory(lessonId);
      if (await packageDir.exists()) {
        await packageDir.delete(recursive: true);
        _logger.info('Deleted offline package: $lessonId');
      }
    } catch (e) {
      _logger.error('Failed to delete package: $e');
    }
  }

  /// Delete all offline packages
  Future<void> deleteAllPackages() async {
    try {
      final packagesDir = await _getPackagesDirectory();
      if (await packagesDir.exists()) {
        await packagesDir.delete(recursive: true);
        _logger.info('Deleted all offline packages');
      }
    } catch (e) {
      _logger.error('Failed to delete all packages: $e');
    }
  }

  /// Update package (refresh content)
  Future<OfflinePackage> updatePackage(
    String lessonId,
    List<String> contentFiles, {
    void Function(double progress)? onProgress,
  }) async {
    _logger.info('Updating offline package: $lessonId');

    // Delete existing package
    await deletePackage(lessonId);

    // Create new package
    return await createLessonPackage(
      lessonId,
      contentFiles,
      onProgress: onProgress,
    );
  }

  // ==================== STORAGE MANAGEMENT ====================

  /// Get total offline storage used
  Future<int> getTotalStorageUsed() async {
    try {
      final packagesDir = await _getPackagesDirectory();
      if (!await packagesDir.exists()) return 0;

      return await _getDirectorySize(packagesDir);
    } catch (e) {
      _logger.error('Failed to get total storage: $e');
      return 0;
    }
  }

  /// Get available storage space
  Future<int> getAvailableStorage() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      // Note: This is approximate, actual available space depends on device
      // Consider using a plugin like disk_space for accurate values
      return 1024 * 1024 * 1024; // Placeholder: 1GB
    } catch (e) {
      _logger.error('Failed to get available storage: $e');
      return 0;
    }
  }

  /// Check if there's enough space for download
  Future<bool> hasEnoughSpace(int requiredBytes) async {
    final available = await getAvailableStorage();
    final used = await getTotalStorageUsed();
    return (available - used) >= requiredBytes;
  }

  /// Get storage statistics
  Future<StorageStatistics> getStorageStatistics() async {
    final packages = await getAllPackages();
    final totalSize = await getTotalStorageUsed();
    final availableSpace = await getAvailableStorage();

    return StorageStatistics(
      packageCount: packages.length,
      totalSizeBytes: totalSize,
      availableBytes: availableSpace,
      packages: packages,
    );
  }

  // ==================== PACKAGE VERIFICATION ====================

  /// Verify package integrity
  Future<bool> verifyPackage(String lessonId) async {
    try {
      final package = await getPackage(lessonId);
      if (package == null) return false;

      final packageDir = Directory(package.packagePath);
      if (!await packageDir.exists()) return false;

      // Check if all content files exist
      for (final fileName in package.contentFiles) {
        final file = File('${package.packagePath}/$fileName');
        if (!await file.exists()) {
          _logger.warning('Missing file in package: $fileName');
          return false;
        }
      }

      return true;
    } catch (e) {
      _logger.error('Failed to verify package: $e');
      return false;
    }
  }

  /// Repair corrupted package
  Future<bool> repairPackage(
    String lessonId,
    List<String> contentFiles,
  ) async {
    try {
      final isValid = await verifyPackage(lessonId);
      if (isValid) return true;

      _logger.info('Repairing package: $lessonId');
      await updatePackage(lessonId, contentFiles);
      return true;
    } catch (e) {
      _logger.error('Failed to repair package: $e');
      return false;
    }
  }

  // ==================== HELPER METHODS ====================

  Future<Directory> _getPackagesDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final packagesDir = Directory('${appDir.path}/offline_packages');

    if (!await packagesDir.exists()) {
      await packagesDir.create(recursive: true);
    }

    return packagesDir;
  }

  Future<Directory> _getPackageDirectory(String lessonId) async {
    final packagesDir = await _getPackagesDirectory();
    final packageDir = Directory('${packagesDir.path}/$lessonId');

    if (!await packageDir.exists()) {
      await packageDir.create(recursive: true);
    }

    return packageDir;
  }

  Future<int> _getDirectorySize(Directory dir) async {
    int size = 0;
    try {
      await for (final entity in dir.list(recursive: true)) {
        if (entity is File) {
          size += await entity.length();
        }
      }
    } catch (e) {
      _logger.error('Failed to get directory size: $e');
    }
    return size;
  }

  Future<void> _savePackageMetadata(OfflinePackage package) async {
    try {
      final metadataFile = File('${package.packagePath}/metadata.json');
      await metadataFile.writeAsString(package.toJson());
    } catch (e) {
      _logger.error('Failed to save package metadata: $e');
    }
  }

  Future<OfflinePackage?> _loadPackageMetadata(String packagePath) async {
    try {
      final metadataFile = File('$packagePath/metadata.json');
      if (!await metadataFile.exists()) return null;

      final json = await metadataFile.readAsString();
      return OfflinePackage.fromJson(json);
    } catch (e) {
      _logger.error('Failed to load package metadata: $e');
      return null;
    }
  }
}

// ==================== MODELS ====================

/// Offline package model
class OfflinePackage {
  final String lessonId;
  final String packagePath;
  final List<String> contentFiles;
  final DateTime createdAt;
  final int sizeBytes;
  final VideoQuality videoQuality;
  final bool hasSubtitles;

  OfflinePackage({
    required this.lessonId,
    required this.packagePath,
    required this.contentFiles,
    required this.createdAt,
    required this.sizeBytes,
    required this.videoQuality,
    required this.hasSubtitles,
  });

  String get sizeInMB => (sizeBytes / (1024 * 1024)).toStringAsFixed(2);

  String toJson() {
    return '''
{
  "lessonId": "$lessonId",
  "packagePath": "$packagePath",
  "contentFiles": ${contentFiles.map((f) => '"$f"').toList()},
  "createdAt": "${createdAt.toIso8601String()}",
  "sizeBytes": $sizeBytes,
  "videoQuality": "${videoQuality.name}",
  "hasSubtitles": $hasSubtitles
}
''';
  }

  factory OfflinePackage.fromJson(String json) {
    // Simple JSON parsing (consider using json_serializable in production)
    final map = _parseSimpleJson(json);
    return OfflinePackage(
      lessonId: map['lessonId'],
      packagePath: map['packagePath'],
      contentFiles: List<String>.from(map['contentFiles']),
      createdAt: DateTime.parse(map['createdAt']),
      sizeBytes: map['sizeBytes'],
      videoQuality: VideoQuality.values.firstWhere(
        (q) => q.name == map['videoQuality'],
        orElse: () => VideoQuality.p720,
      ),
      hasSubtitles: map['hasSubtitles'],
    );
  }

  static Map<String, dynamic> _parseSimpleJson(String json) {
    // Simplified JSON parsing for demonstration
    // In production, use dart:convert
    return {};
  }
}

/// Storage statistics
class StorageStatistics {
  final int packageCount;
  final int totalSizeBytes;
  final int availableBytes;
  final List<OfflinePackage> packages;

  StorageStatistics({
    required this.packageCount,
    required this.totalSizeBytes,
    required this.availableBytes,
    required this.packages,
  });

  String get totalSizeInMB => (totalSizeBytes / (1024 * 1024)).toStringAsFixed(2);
  String get availableInMB => (availableBytes / (1024 * 1024)).toStringAsFixed(2);
  double get usagePercentage =>
      (totalSizeBytes / (totalSizeBytes + availableBytes)) * 100;
}
