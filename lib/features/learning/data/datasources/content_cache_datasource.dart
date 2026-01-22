import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/constants/hive_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/offline_content_model.dart';

/// Local data source for offline content caching using Hive
class ContentCacheDataSource {
  late Box<OfflineContentModel> _contentBox;
  bool _isInitialized = false;

  /// Initialize the data source
  Future<void> init() async {
    if (_isInitialized) return;
    
    try {
      _contentBox = await Hive.openBox<OfflineContentModel>(
        HiveConstants.offlineContentBox,
      );
      _isInitialized = true;
    } catch (e) {
      throw CacheException(message: 'Failed to initialize content cache data source: $e');
    }
  }

  void _ensureInitialized() {
    if (!_isInitialized) {
      throw CacheException(message: 'ContentCacheDataSource not initialized');
    }
  }

  /// Cache content
  Future<OfflineContentModel> cacheContent(
    OfflineContentModel content,
  ) async {
    _ensureInitialized();
    try {
      await _contentBox.put(content.contentId, content);
      return content;
    } catch (e) {
      throw CacheException(message: 'Failed to cache content: $e');
    }
  }

  /// Get cached content
  OfflineContentModel? getCachedContent(String contentId) {
    _ensureInitialized();
    return _contentBox.get(contentId);
  }

  /// Get all cached content
  List<OfflineContentModel> getAllCachedContent() {
    _ensureInitialized();
    return _contentBox.values.toList();
  }

  /// Delete cached content
  Future<void> deleteCachedContent(String contentId) async {
    _ensureInitialized();
    try {
      await _contentBox.delete(contentId);
    } catch (e) {
      throw CacheException(message: 'Failed to delete cached content: $e');
    }
  }

  /// Clear all cached content
  Future<int> clearAllCache() async {
    _ensureInitialized();
    try {
      final count = _contentBox.length;
      await _contentBox.clear();
      return count;
    } catch (e) {
      throw CacheException(message: 'Failed to clear cache: $e');
    }
  }

  /// Get total cache size (sum of all content sizes)
  int getCacheSize() {
    _ensureInitialized();
    return _contentBox.values.fold<int>(
      0,
      (sum, content) => sum + content.size,
    );
  }

  /// Close the data source
  Future<void> close() async {
    if (_isInitialized) {
      await _contentBox.close();
      _isInitialized = false;
    }
  }
}
