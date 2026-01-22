import 'package:hive/hive.dart';

part 'offline_content_model.g.dart';

@HiveType(typeId: 2)
class OfflineContentModel extends HiveObject {
  @HiveField(0)
  final String contentId; // e.g., "lesson_math_intro_01_video"

  @HiveField(1)
  final String type; // 'video', 'json', 'image', 'audio'

  @HiveField(2)
  final String url; // CDN link or local file path

  @HiveField(3)
  final int size; // bytes

  @HiveField(4)
  final String cachedDate; // ISO 8601 format

  @HiveField(5)
  final dynamic data; // For JSON content

  OfflineContentModel({
    required this.contentId,
    required this.type,
    required this.url,
    required this.size,
    required this.cachedDate,
    this.data,
  });

  /// Create a copy with updated fields
  OfflineContentModel copyWith({
    String? contentId,
    String? type,
    String? url,
    int? size,
    String? cachedDate,
    dynamic data,
  }) {
    return OfflineContentModel(
      contentId: contentId ?? this.contentId,
      type: type ?? this.type,
      url: url ?? this.url,
      size: size ?? this.size,
      cachedDate: cachedDate ?? this.cachedDate,
      data: data ?? this.data,
    );
  }

  /// Check if content is expired
  bool isExpired(int expirationDays) {
    final cacheDateTime = DateTime.parse(cachedDate);
    final now = DateTime.now();
    final difference = now.difference(cacheDateTime).inDays;
    return difference > expirationDays;
  }

  /// Get size in MB
  double get sizeInMB {
    return size / (1024 * 1024);
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'contentId': contentId,
      'type': type,
      'url': url,
      'size': size,
      'cachedDate': cachedDate,
      'data': data,
    };
  }

  /// Create from JSON
  factory OfflineContentModel.fromJson(Map<String, dynamic> json) {
    return OfflineContentModel(
      contentId: json['contentId'] as String,
      type: json['type'] as String,
      url: json['url'] as String,
      size: json['size'] as int,
      cachedDate: json['cachedDate'] as String,
      data: json['data'],
    );
  }
}
