import 'package:flutter_test/flutter_test.dart';
import 'package:guided/features/learning/domain/entities/lesson.dart';

void main() {
  group('Lesson Entity Tests', () {
    late Lesson testLesson;
    late DateTime testDate;

    setUp(() {
      testDate = DateTime(2024, 1, 15);
      testLesson = Lesson(
        id: 'lesson_1',
        title: 'Introduction to Math',
        description: 'Learn basic math concepts',
        thumbnailUrl: 'https://example.com/thumb.jpg',
        durationMinutes: 30,
        difficulty: 'easy',
        xpReward: 100,
        tags: ['math', 'beginner'],
        category: 'mathematics',
        gradeLevel: 3,
        isLocked: false,
        prerequisites: null,
        progress: 0.5,
        lastAccessedAt: testDate,
        createdAt: testDate,
        updatedAt: testDate,
      );
    });

    test('should create lesson with all fields', () {
      expect(testLesson.id, equals('lesson_1'));
      expect(testLesson.title, equals('Introduction to Math'));
      expect(testLesson.description, equals('Learn basic math concepts'));
      expect(testLesson.durationMinutes, equals(30));
      expect(testLesson.difficulty, equals('easy'));
      expect(testLesson.xpReward, equals(100));
      expect(testLesson.tags, contains('math'));
      expect(testLesson.category, equals('mathematics'));
      expect(testLesson.gradeLevel, equals(3));
      expect(testLesson.isLocked, isFalse);
      expect(testLesson.progress, equals(0.5));
    });

    test('should create lesson with minimal required fields', () {
      final minimalLesson = Lesson(
        id: 'lesson_2',
        title: 'Test Lesson',
        durationMinutes: 15,
        difficulty: 'medium',
        xpReward: 50,
        tags: [],
        category: 'test',
        gradeLevel: 1,
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(minimalLesson.id, equals('lesson_2'));
      expect(minimalLesson.description, isNull);
      expect(minimalLesson.thumbnailUrl, isNull);
      expect(minimalLesson.isLocked, isFalse);
      expect(minimalLesson.progress, isNull);
    });

    test('copyWith should create new instance with updated fields', () {
      final updated = testLesson.copyWith(
        title: 'Updated Title',
        progress: 0.75,
      );

      expect(updated.title, equals('Updated Title'));
      expect(updated.progress, equals(0.75));
      expect(updated.id, equals(testLesson.id)); // Unchanged
      expect(updated.difficulty, equals(testLesson.difficulty)); // Unchanged
    });

    test('copyWith should not modify original', () {
      final original = testLesson.copyWith();
      expect(original, equals(testLesson));
      expect(identical(original, testLesson), isFalse);
    });

    test('isCompleted should return true when progress is 1.0', () {
      final completed = testLesson.copyWith(progress: 1.0);
      expect(completed.isCompleted, isTrue);
    });

    test('isCompleted should return false when progress is less than 1.0', () {
      expect(testLesson.isCompleted, isFalse);
    });

    test('isCompleted should return false when progress is null', () {
      final noProgress = testLesson.copyWith(progress: null);
      expect(noProgress.isCompleted, isFalse);
    });

    test('isInProgress should return true when progress is between 0 and 1', () {
      expect(testLesson.isInProgress, isTrue);
    });

    test('isInProgress should return false when progress is 0', () {
      final notStarted = testLesson.copyWith(progress: 0.0);
      expect(notStarted.isInProgress, isFalse);
    });

    test('isInProgress should return false when progress is 1', () {
      final completed = testLesson.copyWith(progress: 1.0);
      expect(completed.isInProgress, isFalse);
    });

    test('isNew should return true when never accessed', () {
      final newLesson = Lesson(
        id: 'new_lesson',
        title: 'New Lesson',
        durationMinutes: 30,
        difficulty: 'easy',
        xpReward: 100,
        tags: [],
        category: 'test',
        gradeLevel: 1,
        lastAccessedAt: null,
        createdAt: testDate,
        updatedAt: testDate,
      );
      expect(newLesson.isNew, isTrue);
    });

    test('isNew should return false when accessed', () {
      expect(testLesson.isNew, isFalse);
    });

    test('difficultyColor should return correct color for easy', () {
      expect(testLesson.difficultyColor, equals('green'));
    });

    test('difficultyColor should return correct color for medium', () {
      final medium = testLesson.copyWith(difficulty: 'medium');
      expect(medium.difficultyColor, equals('orange'));
    });

    test('difficultyColor should return correct color for hard', () {
      final hard = testLesson.copyWith(difficulty: 'hard');
      expect(hard.difficultyColor, equals('red'));
    });

    test('difficultyColor should return grey for unknown difficulty', () {
      final unknown = testLesson.copyWith(difficulty: 'impossible');
      expect(unknown.difficultyColor, equals('grey'));
    });

    test('estimatedTime should format minutes correctly', () {
      final shortLesson = testLesson.copyWith(durationMinutes: 45);
      expect(shortLesson.estimatedTime, equals('45 min'));
    });

    test('estimatedTime should format hours correctly', () {
      final longLesson = testLesson.copyWith(durationMinutes: 120);
      expect(longLesson.estimatedTime, equals('2h'));
    });

    test('estimatedTime should format hours and minutes', () {
      final mixedLesson = testLesson.copyWith(durationMinutes: 90);
      expect(mixedLesson.estimatedTime, equals('1h 30m'));
    });

    test('equality should work for same values', () {
      final lesson1 = Lesson(
        id: 'test',
        title: 'Test',
        durationMinutes: 30,
        difficulty: 'easy',
        xpReward: 100,
        tags: ['tag1'],
        category: 'cat',
        gradeLevel: 1,
        createdAt: testDate,
        updatedAt: testDate,
      );

      final lesson2 = Lesson(
        id: 'test',
        title: 'Test',
        durationMinutes: 30,
        difficulty: 'easy',
        xpReward: 100,
        tags: ['tag1'],
        category: 'cat',
        gradeLevel: 1,
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(lesson1, equals(lesson2));
    });

    test('equality should fail for different values', () {
      final lesson2 = testLesson.copyWith(title: 'Different Title');
      expect(testLesson, isNot(equals(lesson2)));
    });

    test('should handle locked lessons', () {
      final locked = testLesson.copyWith(isLocked: true);
      expect(locked.isLocked, isTrue);
    });

    test('should handle prerequisites', () {
      final withPrereqs = testLesson.copyWith(
        prerequisites: ['lesson_0', 'lesson_base'],
      );
      expect(withPrereqs.prerequisites, hasLength(2));
      expect(withPrereqs.prerequisites, contains('lesson_0'));
    });

    test('should handle empty tags list', () {
      final noTags = testLesson.copyWith(tags: []);
      expect(noTags.tags, isEmpty);
    });

    test('should handle multiple tags', () {
      final manyTags = testLesson.copyWith(
        tags: ['tag1', 'tag2', 'tag3', 'tag4'],
      );
      expect(manyTags.tags, hasLength(4));
    });

    test('should handle grade levels', () {
      for (var grade = 1; grade <= 12; grade++) {
        final graded = testLesson.copyWith(gradeLevel: grade);
        expect(graded.gradeLevel, equals(grade));
      }
    });
  });
}
