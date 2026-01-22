import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../../core/services/cloud_storage_service.dart';
import '../../../core/utils/logger.dart';

/// Service for content delivery with caching and CDN integration
class ContentDeliveryService {
  final CloudStorageDataSource _cloudStorage;
  final AppLogger _logger = AppLogger();

  ContentDeliveryService({
    CloudStorageDataSource? cloudStorage,
  }) : _cloudStorage = cloudStorage ?? CloudStorageDataSource();

  // ==================== CDN INTEGRATION ====================

  /// Get CDN URL for content with fallback to Cloud Storage
  Future<String> getContentUrl(
    String lessonId,
    String fileName, {
    String? cdnBaseUrl,
  }) async {
    try {
      // Try CDN first if available
      if (cdnBaseUrl != null) {
        final cdnUrl = '$cdnBaseUrl/lessons/$lessonId/$fileName';
        _logger.debug('Using CDN URL: $cdnUrl');
        return cdnUrl;
      }

      // Fallback to Cloud Storage
      final storageUrl = await _cloudStorage.getLessonContentUrl(
        lessonId,
        fileName,
      );
      _logger.debug('Using Cloud Storage URL: $storageUrl');
      return storageUrl;
    } catch (e) {
      _logger.error('Failed to get content URL: $e');
      rethrow;
    }
  }

  // ==================== PROGRESSIVE VIDEO LOADING ====================

  /// Get adaptive video URL based on quality and network
  Future<String> getAdaptiveVideoUrl(
    String lessonId,
    String videoId, {
    VideoQuality? preferredQuality,
    NetworkSpeed? networkSpeed,
    String? cdnBaseUrl,
  }) async {
    // Determine best quality based on network speed
    final quality = preferredQuality ??
        _getBestQualityForNetwork(networkSpeed ?? NetworkSpeed.medium);

    final fileName = 'videos/${videoId}_${quality.name}.mp4';
    return await getContentUrl(lessonId, fileName, cdnBaseUrl: cdnBaseUrl);
  }

  VideoQuality _getBestQualityForNetwork(NetworkSpeed speed) {
    switch (speed) {
      case NetworkSpeed.slow:
        return VideoQuality.p360;
      case NetworkSpeed.medium:
        return VideoQuality.p720;
      case NetworkSpeed.fast:
        return VideoQuality.p1080;
    }
  }

  /// Get video manifest for adaptive streaming (HLS/DASH)
  Future<String> getVideoManifest(
    String lessonId,
    String videoId, {
    StreamingProtocol protocol = StreamingProtocol.hls,
  }) async {
    final extension = protocol == StreamingProtocol.hls ? 'm3u8' : 'mpd';
    return await getContentUrl(lessonId, 'videos/$videoId.$extension');
  }

  // ==================== CONTENT CACHING ====================

  /// Cache content locally
  Future<File> cacheContent(
    String lessonId,
    String fileName, {
    void Function(double progress)? onProgress,
  }) async {
    try {
      _logger.info('Caching content: $lessonId/$fileName');

      // Get cache directory
      final cacheDir = await _getCacheDirectory(lessonId);
      final localPath = '${cacheDir.path}/$fileName';
      final file = File(localPath);

      // Check if already cached
      if (await file.exists()) {
        _logger.debug('Content already cached: $localPath');
        return file;
      }

      // Download from Cloud Storage
      final downloadedFile = await _cloudStorage.downloadLessonContent(
        lessonId,
        fileName,
        localPath,
        onProgress: onProgress,
      );

      _logger.info('Content cached successfully: $localPath');
      return downloadedFile;
    } catch (e) {
      _logger.error('Failed to cache content: $e');
      rethrow;
    }
  }

  /// Get cached content if available
  Future<File?> getCachedContent(String lessonId, String fileName) async {
    try {
      final cacheDir = await _getCacheDirectory(lessonId);
      final file = File('${cacheDir.path}/$fileName');

      if (await file.exists()) {
        _logger.debug('Found cached content: ${file.path}');
        return file;
      }

      return null;
    } catch (e) {
      _logger.error('Failed to get cached content: $e');
      return null;
    }
  }

  /// Check if content is cached
  Future<bool> isContentCached(String lessonId, String fileName) async {
    final file = await getCachedContent(lessonId, fileName);
    return file != null;
  }

  /// Get cache directory for lesson
  Future<Directory> _getCacheDirectory(String lessonId) async {
    final appDir = await getApplicationDocumentsDirectory();
    final cacheDir = Directory('${appDir.path}/lesson_cache/$lessonId');

    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }

    return cacheDir;
  }

  /// Clear lesson cache
  Future<void> clearLessonCache(String lessonId) async {
    try {
      final cacheDir = await _getCacheDirectory(lessonId);
      if (await cacheDir.exists()) {
        await cacheDir.delete(recursive: true);
        _logger.info('Cleared cache for lesson: $lessonId');
      }
    } catch (e) {
      _logger.error('Failed to clear lesson cache: $e');
    }
  }

  /// Clear all content cache
  Future<void> clearAllCache() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final cacheDir = Directory('${appDir.path}/lesson_cache');

      if (await cacheDir.exists()) {
        await cacheDir.delete(recursive: true);
        _logger.info('Cleared all content cache');
      }
    } catch (e) {
      _logger.error('Failed to clear all cache: $e');
    }
  }

  /// Get cache size for lesson
  Future<int> getLessonCacheSize(String lessonId) async {
    try {
      final cacheDir = await _getCacheDirectory(lessonId);
      if (!await cacheDir.exists()) return 0;

      int totalSize = 0;
      await for (final entity in cacheDir.list(recursive: true)) {
        if (entity is File) {
          totalSize += await entity.length();
        }
      }

      return totalSize;
    } catch (e) {
      _logger.error('Failed to get cache size: $e');
      return 0;
    }
  }

  /// Get total cache size
  Future<int> getTotalCacheSize() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final cacheDir = Directory('${appDir.path}/lesson_cache');

      if (!await cacheDir.exists()) return 0;

      int totalSize = 0;
      await for (final entity in cacheDir.list(recursive: true)) {
        if (entity is File) {
          totalSize += await entity.length();
        }
      }

      return totalSize;
    } catch (e) {
      _logger.error('Failed to get total cache size: $e');
      return 0;
    }
  }

  // ==================== PRELOADING ====================

  /// Preload lesson content in background
  Future<void> preloadLessonContent(
    String lessonId,
    List<String> fileNames, {
    void Function(String fileName, double progress)? onProgress,
  }) async {
    _logger.info('Preloading content for lesson: $lessonId');

    for (final fileName in fileNames) {
      try {
        await cacheContent(
          lessonId,
          fileName,
          onProgress: (progress) {
            onProgress?.call(fileName, progress);
          },
        );
      } catch (e) {
        _logger.warning('Failed to preload $fileName: $e');
        // Continue with next file
      }
    }

    _logger.info('Preloading completed for lesson: $lessonId');
  }

  // ==================== CACHE MANAGEMENT ====================

  /// Implement LRU cache eviction
  Future<void> evictLRUCache(int maxSizeBytes) async {
    try {
      final totalSize = await getTotalCacheSize();
      if (totalSize <= maxSizeBytes) return;

      _logger.info('Cache size ($totalSize) exceeds limit ($maxSizeBytes)');

      final appDir = await getApplicationDocumentsDirectory();
      final cacheDir = Directory('${appDir.path}/lesson_cache');

      // Get all lesson directories with last access time
      final lessonDirs = <FileSystemEntity, DateTime>{};
      await for (final entity in cacheDir.list()) {
        if (entity is Directory) {
          final stat = await entity.stat();
          lessonDirs[entity] = stat.accessed;
        }
      }

      // Sort by access time (oldest first)
      final sorted = lessonDirs.entries.toList()
        ..sort((a, b) => a.value.compareTo(b.value));

      // Delete oldest until under limit
      int currentSize = totalSize;
      for (final entry in sorted) {
        if (currentSize <= maxSizeBytes) break;

        final dirSize = await _getDirectorySize(entry.key as Directory);
        await entry.key.delete(recursive: true);
        currentSize -= dirSize;

        _logger.info('Evicted cache: ${entry.key.path}');
      }
    } catch (e) {
      _logger.error('Failed to evict LRU cache: $e');
    }
  }

  Future<int> _getDirectorySize(Directory dir) async {
    int size = 0;
    await for (final entity in dir.list(recursive: true)) {
      if (entity is File) {
        size += await entity.length();
      }
    }
    return size;
  }
}

// ==================== ENUMS ====================

enum VideoQuality {
  p360,
  p720,
  p1080,
  p1440,
  p2160,
}

enum NetworkSpeed {
  slow, // < 1 Mbps
  medium, // 1-5 Mbps
  fast, // > 5 Mbps
}

enum StreamingProtocol {
  hls, // HTTP Live Streaming (Apple)
  dash, // Dynamic Adaptive Streaming over HTTP
}
