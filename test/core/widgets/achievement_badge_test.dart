import 'package:flutter_test/flutter_test.dart';
import 'package:guided/core/widgets/achievement_badge.dart';

void main() {
  group('Achievement Entity Tests', () {
    late Achievement testAchievement;
    late DateTime testDate;

    setUp(() {
      testDate = DateTime(2024, 1, 15);
      testAchievement = Achievement(
        id: 'achievement_1',
        title: 'First Lesson',
        description: 'Complete your first lesson',
        category: 'lessons',
        tier: 'bronze',
        xpReward: 50,
        isUnlocked: false,
      );
    });

    test('should create achievement with all fields', () {
      final achievement = Achievement(
        id: 'test_1',
        title: 'Test Achievement',
        description: 'Test description',
        category: 'lessons',
        tier: 'gold',
        xpReward: 100,
        isUnlocked: true,
        unlockedAt: testDate,
      );

      expect(achievement.id, equals('test_1'));
      expect(achievement.title, equals('Test Achievement'));
      expect(achievement.description, equals('Test description'));
      expect(achievement.category, equals('lessons'));
      expect(achievement.tier, equals('gold'));
      expect(achievement.xpReward, equals(100));
      expect(achievement.isUnlocked, isTrue);
      expect(achievement.unlockedAt, equals(testDate));
    });

    test('should create achievement with default values', () {
      expect(testAchievement.tier, equals('bronze'));
      expect(testAchievement.isUnlocked, isFalse);
      expect(testAchievement.unlockedAt, isNull);
    });

    test('copyWith should update specified fields', () {
      final updated = testAchievement.copyWith(
        isUnlocked: true,
        unlockedAt: testDate,
      );

      expect(updated.isUnlocked, isTrue);
      expect(updated.unlockedAt, equals(testDate));
      expect(updated.id, equals(testAchievement.id));
      expect(updated.title, equals(testAchievement.title));
    });

    test('should handle all achievement categories', () {
      final categories = ['lessons', 'streak', 'attention', 'quiz', 'time', 'special'];
      
      for (final category in categories) {
        final achievement = testAchievement.copyWith(category: category);
        expect(achievement.category, equals(category));
      }
    });

    test('should handle all achievement tiers', () {
      final tiers = ['bronze', 'silver', 'gold', 'platinum', 'diamond'];
      
      for (final tier in tiers) {
        final achievement = testAchievement.copyWith(tier: tier);
        expect(achievement.tier, equals(tier));
      }
    });

    test('should handle various XP rewards', () {
      final rewards = [10, 50, 100, 250, 500, 1000];
      
      for (final reward in rewards) {
        final achievement = testAchievement.copyWith(xpReward: reward);
        expect(achievement.xpReward, equals(reward));
      }
    });

    test('locked achievement should not have unlock date', () {
      expect(testAchievement.isUnlocked, isFalse);
      expect(testAchievement.unlockedAt, isNull);
    });

    test('unlocked achievement can have unlock date', () {
      final unlocked = testAchievement.copyWith(
        isUnlocked: true,
        unlockedAt: testDate,
      );
      
      expect(unlocked.isUnlocked, isTrue);
      expect(unlocked.unlockedAt, equals(testDate));
    });

    test('copyWith with no parameters should return equal object', () {
      final copy = testAchievement.copyWith();
      expect(copy.id, equals(testAchievement.id));
      expect(copy.title, equals(testAchievement.title));
      expect(copy.category, equals(testAchievement.category));
      expect(copy.isUnlocked, equals(testAchievement.isUnlocked));
    });

    test('should handle long titles', () {
      final longTitle = 'This is a very long achievement title that might wrap';
      final achievement = testAchievement.copyWith(title: longTitle);
      expect(achievement.title, equals(longTitle));
    });

    test('should handle long descriptions', () {
      final longDesc = 'This is a very long description that explains the achievement in great detail';
      final achievement = testAchievement.copyWith(description: longDesc);
      expect(achievement.description, equals(longDesc));
    });

    test('should create streak achievement', () {
      final streak = Achievement(
        id: 'streak_1',
        title: '7 Day Streak',
        description: 'Learn for 7 days in a row',
        category: 'streak',
        tier: 'silver',
        xpReward: 150,
      );

      expect(streak.category, equals('streak'));
    });

    test('should create attention achievement', () {
      final attention = Achievement(
        id: 'attention_1',
        title: 'Focused Learner',
        description: 'Maintain 90% attention for 30 minutes',
        category: 'attention',
        tier: 'gold',
        xpReward: 200,
      );

      expect(attention.category, equals('attention'));
    });

    test('should create quiz achievement', () {
      final quiz = Achievement(
        id: 'quiz_1',
        title: 'Quiz Master',
        description: 'Score 100% on 5 quizzes',
        category: 'quiz',
        tier: 'platinum',
        xpReward: 300,
      );

      expect(quiz.category, equals('quiz'));
    });

    test('should create time-based achievement', () {
      final time = Achievement(
        id: 'time_1',
        title: 'Time Traveler',
        description: 'Learn for 100 hours total',
        category: 'time',
        tier: 'diamond',
        xpReward: 500,
      );

      expect(time.category, equals('time'));
    });

    test('should create special achievement', () {
      final special = Achievement(
        id: 'special_1',
        title: 'Early Adopter',
        description: 'One of the first 100 users',
        category: 'special',
        tier: 'platinum',
        xpReward: 1000,
      );

      expect(special.category, equals('special'));
    });
  });
}
