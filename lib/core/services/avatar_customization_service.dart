import 'package:equatable/equatable.dart';
import '../utils/logger.dart';
import '../error/failures.dart';
import 'package:dartz/dartz.dart';

/// Service for avatar customization
class AvatarCustomizationService {
  final AppLogger _logger = AppLogger();

  // ==================== AVATAR PARTS ====================

  /// Get available avatar parts
  Future<Either<Failure, AvatarParts>> getAvailableParts({
    required String userId,
    required int userLevel,
    required List<String> unlockedAchievements,
  }) async {
    try {
      _logger.info('Fetching available avatar parts for user: $userId');

      final parts = AvatarParts(
        heads: _getHeadOptions(userLevel, unlockedAchievements),
        eyes: _getEyeOptions(userLevel, unlockedAchievements),
        mouths: _getMouthOptions(userLevel, unlockedAchievements),
        hairstyles: _getHairstyleOptions(userLevel, unlockedAchievements),
        accessories: _getAccessoryOptions(userLevel, unlockedAchievements),
        backgrounds: _getBackgroundOptions(userLevel, unlockedAchievements),
        colors: _getColorOptions(userLevel),
      );

      return Right(parts);
    } catch (e) {
      _logger.error('Failed to fetch avatar parts: $e');
      return Left(ServerFailure('Failed to fetch avatar parts'));
    }
  }

  /// Get avatar part by ID
  Future<Either<Failure, AvatarPart>> getPartById(String partId) async {
    try {
      // In production, fetch from database
      return Right(AvatarPart(
        id: partId,
        name: 'Part Name',
        category: AvatarPartCategory.head,
        imageUrl: 'https://example.com/part.png',
        unlockRequirement: null,
        isUnlocked: true,
      ));
    } catch (e) {
      _logger.error('Failed to fetch part: $e');
      return Left(ServerFailure('Failed to fetch part'));
    }
  }

  // ==================== AVATAR CREATION ====================

  /// Create custom avatar
  Future<Either<Failure, CustomAvatar>> createAvatar({
    required String userId,
    required String headId,
    required String eyesId,
    required String mouthId,
    required String hairstyleId,
    String? accessoryId,
    required String backgroundId,
    required Map<String, String> colors,
  }) async {
    try {
      _logger.info('Creating custom avatar for user: $userId');

      final avatar = CustomAvatar(
        userId: userId,
        headId: headId,
        eyesId: eyesId,
        mouthId: mouthId,
        hairstyleId: hairstyleId,
        accessoryId: accessoryId,
        backgroundId: backgroundId,
        colors: colors,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      return Right(avatar);
    } catch (e) {
      _logger.error('Failed to create avatar: $e');
      return Left(ServerFailure('Failed to create avatar'));
    }
  }

  /// Update avatar
  Future<Either<Failure, CustomAvatar>> updateAvatar({
    required CustomAvatar currentAvatar,
    String? headId,
    String? eyesId,
    String? mouthId,
    String? hairstyleId,
    String? accessoryId,
    String? backgroundId,
    Map<String, String>? colors,
  }) async {
    try {
      _logger.info('Updating avatar for user: ${currentAvatar.userId}');

      final updated = currentAvatar.copyWith(
        headId: headId,
        eyesId: eyesId,
        mouthId: mouthId,
        hairstyleId: hairstyleId,
        accessoryId: accessoryId,
        backgroundId: backgroundId,
        colors: colors,
      );

      return Right(updated);
    } catch (e) {
      _logger.error('Failed to update avatar: $e');
      return Left(ServerFailure('Failed to update avatar'));
    }
  }

  /// Get user's current avatar
  Future<Either<Failure, CustomAvatar>> getUserAvatar(String userId) async {
    try {
      _logger.info('Fetching avatar for user: $userId');

      // In production, fetch from Firestore
      return Right(CustomAvatar(
        userId: userId,
        headId: 'head_default',
        eyesId: 'eyes_default',
        mouthId: 'mouth_default',
        hairstyleId: 'hair_default',
        backgroundId: 'bg_default',
        colors: {'skin': '#FFD2A6', 'hair': '#8B4513', 'eyes': '#4A7C8E'},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));
    } catch (e) {
      _logger.error('Failed to fetch avatar: $e');
      return Left(ServerFailure('Failed to fetch avatar'));
    }
  }

  // ==================== UNLOCK SYSTEM ====================

  /// Check if part is unlocked for user
  bool isPartUnlocked({
    required AvatarPart part,
    required int userLevel,
    required List<String> unlockedAchievements,
    required int totalXP,
  }) {
    if (part.isUnlocked) return true;
    if (part.unlockRequirement == null) return true;

    final req = part.unlockRequirement!;

    switch (req.type) {
      case UnlockType.level:
        return userLevel >= (req.value as int);
      case UnlockType.xp:
        return totalXP >= (req.value as int);
      case UnlockType.achievement:
        return unlockedAchievements.contains(req.value as String);
      case UnlockType.purchase:
        return false; // Would check purchase status
    }
  }

  /// Unlock part for user
  Future<Either<Failure, void>> unlockPart({
    required String userId,
    required String partId,
    required int xpCost,
  }) async {
    try {
      _logger.info('Unlocking part $partId for user $userId (cost: $xpCost XP)');

      // In production, deduct XP and unlock part
      return const Right(null);
    } catch (e) {
      _logger.error('Failed to unlock part: $e');
      return Left(ServerFailure('Failed to unlock part'));
    }
  }

  // ==================== PREVIEW ====================

  /// Generate avatar preview URL
  String generatePreviewUrl(CustomAvatar avatar) {
    // In production, this would generate a composite image URL
    return 'https://api.example.com/avatar/preview?'
        'head=${avatar.headId}&'
        'eyes=${avatar.eyesId}&'
        'mouth=${avatar.mouthId}&'
        'hair=${avatar.hairstyleId}&'
        'bg=${avatar.backgroundId}';
  }

  // ==================== HELPER METHODS ====================

  List<AvatarPart> _getHeadOptions(int level, List<String> achievements) {
    return [
      AvatarPart(
        id: 'head_default',
        name: 'Round Head',
        category: AvatarPartCategory.head,
        imageUrl: '/assets/avatar/heads/round.png',
        isUnlocked: true,
      ),
      AvatarPart(
        id: 'head_square',
        name: 'Square Head',
        category: AvatarPartCategory.head,
        imageUrl: '/assets/avatar/heads/square.png',
        unlockRequirement: UnlockRequirement(
          type: UnlockType.level,
          value: 5,
          description: 'Reach level 5',
        ),
        isUnlocked: level >= 5,
      ),
    ];
  }

  List<AvatarPart> _getEyeOptions(int level, List<String> achievements) {
    return [
      AvatarPart(
        id: 'eyes_default',
        name: 'Normal Eyes',
        category: AvatarPartCategory.eyes,
        imageUrl: '/assets/avatar/eyes/normal.png',
        isUnlocked: true,
      ),
      AvatarPart(
        id: 'eyes_sparkle',
        name: 'Sparkle Eyes',
        category: AvatarPartCategory.eyes,
        imageUrl: '/assets/avatar/eyes/sparkle.png',
        unlockRequirement: UnlockRequirement(
          type: UnlockType.achievement,
          value: 'perfect_score_5',
          description: 'Get 5 perfect scores',
        ),
        isUnlocked: achievements.contains('perfect_score_5'),
      ),
    ];
  }

  List<AvatarPart> _getMouthOptions(int level, List<String> achievements) {
    return [
      AvatarPart(
        id: 'mouth_smile',
        name: 'Smile',
        category: AvatarPartCategory.mouth,
        imageUrl: '/assets/avatar/mouths/smile.png',
        isUnlocked: true,
      ),
    ];
  }

  List<AvatarPart> _getHairstyleOptions(int level, List<String> achievements) {
    return [
      AvatarPart(
        id: 'hair_short',
        name: 'Short Hair',
        category: AvatarPartCategory.hairstyle,
        imageUrl: '/assets/avatar/hair/short.png',
        isUnlocked: true,
      ),
      AvatarPart(
        id: 'hair_long',
        name: 'Long Hair',
        category: AvatarPartCategory.hairstyle,
        imageUrl: '/assets/avatar/hair/long.png',
        unlockRequirement: UnlockRequirement(
          type: UnlockType.xp,
          value: 1000,
          description: 'Earn 1000 XP',
        ),
        isUnlocked: false,
      ),
    ];
  }

  List<AvatarPart> _getAccessoryOptions(int level, List<String> achievements) {
    return [
      AvatarPart(
        id: 'acc_glasses',
        name: 'Glasses',
        category: AvatarPartCategory.accessory,
        imageUrl: '/assets/avatar/accessories/glasses.png',
        unlockRequirement: UnlockRequirement(
          type: UnlockType.level,
          value: 10,
          description: 'Reach level 10',
        ),
        isUnlocked: level >= 10,
      ),
    ];
  }

  List<AvatarPart> _getBackgroundOptions(int level, List<String> achievements) {
    return [
      AvatarPart(
        id: 'bg_default',
        name: 'Blue Background',
        category: AvatarPartCategory.background,
        imageUrl: '/assets/avatar/backgrounds/blue.png',
        isUnlocked: true,
      ),
    ];
  }

  Map<String, List<String>> _getColorOptions(int level) {
    return {
      'skin': ['#FFD2A6', '#F4C2A0', '#E8B896', '#D9A06C', '#8B6F47'],
      'hair': ['#000000', '#8B4513', '#FFD700', '#FF6347', '#9370DB'],
      'eyes': ['#4A7C8E', '#8B4513', '#228B22', '#9370DB', '#FF6347'],
    };
  }
}

// ==================== ENUMS ====================

enum AvatarPartCategory {
  head,
  eyes,
  mouth,
  hairstyle,
  accessory,
  background,
}

enum UnlockType {
  level,
  xp,
  achievement,
  purchase,
}

// ==================== MODELS ====================

/// Avatar part
class AvatarPart extends Equatable {
  final String id;
  final String name;
  final AvatarPartCategory category;
  final String imageUrl;
  final UnlockRequirement? unlockRequirement;
  final bool isUnlocked;
  final int? xpCost;

  const AvatarPart({
    required this.id,
    required this.name,
    required this.category,
    required this.imageUrl,
    this.unlockRequirement,
    required this.isUnlocked,
    this.xpCost,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        category,
        imageUrl,
        unlockRequirement,
        isUnlocked,
        xpCost,
      ];
}

/// Unlock requirement
class UnlockRequirement extends Equatable {
  final UnlockType type;
  final dynamic value;
  final String description;

  const UnlockRequirement({
    required this.type,
    required this.value,
    required this.description,
  });

  @override
  List<Object?> get props => [type, value, description];
}

/// Avatar parts collection
class AvatarParts extends Equatable {
  final List<AvatarPart> heads;
  final List<AvatarPart> eyes;
  final List<AvatarPart> mouths;
  final List<AvatarPart> hairstyles;
  final List<AvatarPart> accessories;
  final List<AvatarPart> backgrounds;
  final Map<String, List<String>> colors;

  const AvatarParts({
    required this.heads,
    required this.eyes,
    required this.mouths,
    required this.hairstyles,
    required this.accessories,
    required this.backgrounds,
    required this.colors,
  });

  @override
  List<Object?> get props => [
        heads,
        eyes,
        mouths,
        hairstyles,
        accessories,
        backgrounds,
        colors,
      ];
}

/// Custom avatar
class CustomAvatar extends Equatable {
  final String userId;
  final String headId;
  final String eyesId;
  final String mouthId;
  final String hairstyleId;
  final String? accessoryId;
  final String backgroundId;
  final Map<String, String> colors;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CustomAvatar({
    required this.userId,
    required this.headId,
    required this.eyesId,
    required this.mouthId,
    required this.hairstyleId,
    this.accessoryId,
    required this.backgroundId,
    required this.colors,
    required this.createdAt,
    required this.updatedAt,
  });

  CustomAvatar copyWith({
    String? headId,
    String? eyesId,
    String? mouthId,
    String? hairstyleId,
    String? accessoryId,
    String? backgroundId,
    Map<String, String>? colors,
  }) {
    return CustomAvatar(
      userId: userId,
      headId: headId ?? this.headId,
      eyesId: eyesId ?? this.eyesId,
      mouthId: mouthId ?? this.mouthId,
      hairstyleId: hairstyleId ?? this.hairstyleId,
      accessoryId: accessoryId ?? this.accessoryId,
      backgroundId: backgroundId ?? this.backgroundId,
      colors: colors ?? this.colors,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
        userId,
        headId,
        eyesId,
        mouthId,
        hairstyleId,
        accessoryId,
        backgroundId,
        colors,
        createdAt,
        updatedAt,
      ];
}
