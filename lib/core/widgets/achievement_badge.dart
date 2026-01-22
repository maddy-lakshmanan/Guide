import 'package:flutter/material.dart';

/// Achievement badge widget for displaying unlocked achievements
class AchievementBadge extends StatelessWidget {
  final Achievement achievement;
  final VoidCallback? onTap;
  final bool compact;

  const AchievementBadge({
    super.key,
    required this.achievement,
    this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return _buildCompactBadge(context);
    }
    return _buildFullBadge(context);
  }

  Widget _buildFullBadge(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: achievement.isUnlocked ? 2 : 0,
        color: achievement.isUnlocked ? null : Colors.grey[100],
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Badge icon
              _buildBadgeIcon(size: 64),
              const SizedBox(height: 12),

              // Title
              Text(
                achievement.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: achievement.isUnlocked ? null : Colors.grey,
                    ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),

              // Description
              Text(
                achievement.description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: achievement.isUnlocked ? Colors.grey[600] : Colors.grey[400],
                    ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),

              // XP reward
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: achievement.isUnlocked
                      ? Colors.amber.withOpacity(0.1)
                      : Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: achievement.isUnlocked ? Colors.amber : Colors.grey,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.stars,
                      size: 14,
                      color: achievement.isUnlocked ? Colors.amber : Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '+${achievement.xpReward} XP',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: achievement.isUnlocked ? Colors.amber[900] : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              // Unlock date
              if (achievement.isUnlocked && achievement.unlockedAt != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    'Unlocked ${_formatDate(achievement.unlockedAt!)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[500],
                          fontSize: 10,
                        ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactBadge(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: achievement.isUnlocked ? null : Colors.grey[100],
          border: Border.all(
            color: achievement.isUnlocked
                ? _getBadgeColor()
                : Colors.grey[300]!,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            // Icon
            _buildBadgeIcon(size: 40),
            const SizedBox(width: 12),

            // Title and XP
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    achievement.title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: achievement.isUnlocked ? null : Colors.grey,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.stars,
                        size: 12,
                        color: achievement.isUnlocked ? Colors.amber : Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '+${achievement.xpReward} XP',
                        style: TextStyle(
                          fontSize: 11,
                          color: achievement.isUnlocked
                              ? Colors.amber[900]
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Checkmark for unlocked
            if (achievement.isUnlocked)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: _getBadgeColor(),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  size: 16,
                  color: Colors.white,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadgeIcon({required double size}) {
    final color = achievement.isUnlocked ? _getBadgeColor() : Colors.grey;

    return Stack(
      alignment: Alignment.center,
      children: [
        // Badge background with glow effect for unlocked
        if (achievement.isUnlocked)
          Container(
            width: size + 16,
            height: size + 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  color.withOpacity(0.3),
                  color.withOpacity(0.0),
                ],
              ),
            ),
          ),

        // Badge icon
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: achievement.isUnlocked
                ? color.withOpacity(0.1)
                : Colors.grey[200],
            shape: BoxShape.circle,
            border: Border.all(
              color: color,
              width: 3,
            ),
          ),
          child: Center(
            child: Icon(
              _getBadgeIcon(),
              size: size * 0.5,
              color: color,
            ),
          ),
        ),

        // Lock icon for locked badges
        if (!achievement.isUnlocked)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.grey,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.lock,
                size: 12,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );
  }

  IconData _getBadgeIcon() {
    switch (achievement.category.toLowerCase()) {
      case 'lessons':
        return Icons.school;
      case 'streak':
        return Icons.local_fire_department;
      case 'attention':
        return Icons.visibility;
      case 'quiz':
        return Icons.quiz;
      case 'time':
        return Icons.access_time;
      case 'special':
        return Icons.star;
      default:
        return Icons.emoji_events;
    }
  }

  Color _getBadgeColor() {
    switch (achievement.tier.toLowerCase()) {
      case 'bronze':
        return Colors.brown;
      case 'silver':
        return Colors.grey[600]!;
      case 'gold':
        return Colors.amber;
      case 'platinum':
        return Colors.purple;
      case 'diamond':
        return Colors.cyan;
      default:
        return Colors.blue;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'today';
    } else if (difference.inDays == 1) {
      return 'yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return weeks == 1 ? '1 week ago' : '$weeks weeks ago';
    } else {
      return '${date.month}/${date.day}/${date.year}';
    }
  }
}

/// Achievement model
class Achievement {
  final String id;
  final String title;
  final String description;
  final String category; // 'lessons', 'streak', 'attention', 'quiz', 'time', 'special'
  final String tier; // 'bronze', 'silver', 'gold', 'platinum', 'diamond'
  final int xpReward;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    this.tier = 'bronze',
    required this.xpReward,
    this.isUnlocked = false,
    this.unlockedAt,
  });

  Achievement copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? tier,
    int? xpReward,
    bool? isUnlocked,
    DateTime? unlockedAt,
  }) {
    return Achievement(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      tier: tier ?? this.tier,
      xpReward: xpReward ?? this.xpReward,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
    );
  }
}

/// Grid of achievement badges
class AchievementGrid extends StatelessWidget {
  final List<Achievement> achievements;
  final Function(Achievement)? onBadgeTap;
  final bool showLockedBadges;
  final int crossAxisCount;

  const AchievementGrid({
    super.key,
    required this.achievements,
    this.onBadgeTap,
    this.showLockedBadges = true,
    this.crossAxisCount = 2,
  });

  @override
  Widget build(BuildContext context) {
    final displayAchievements = showLockedBadges
        ? achievements
        : achievements.where((a) => a.isUnlocked).toList();

    if (displayAchievements.isEmpty) {
      return const Center(
        child: Text('No achievements yet'),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 0.85,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: displayAchievements.length,
      itemBuilder: (context, index) {
        final achievement = displayAchievements[index];
        return AchievementBadge(
          achievement: achievement,
          onTap: onBadgeTap != null ? () => onBadgeTap!(achievement) : null,
        );
      },
    );
  }
}
