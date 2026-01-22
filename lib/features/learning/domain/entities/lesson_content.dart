import 'package:equatable/equatable.dart';

/// Content types supported in lessons
enum ContentType {
  video,
  quiz,
  text,
  game,
  interactive,
}

/// Base class for lesson content
abstract class LessonContent extends Equatable {
  final String id;
  final ContentType type;
  final String title;
  final int durationMinutes;
  final int order;

  const LessonContent({
    required this.id,
    required this.type,
    required this.title,
    required this.durationMinutes,
    required this.order,
  });

  @override
  List<Object?> get props => [id, type, title, durationMinutes, order];
}

/// Video content block
class VideoContent extends LessonContent {
  final String videoUrl;
  final String? thumbnailUrl;
  final String? subtitlesUrl;
  final int videoLengthSeconds;
  final List<String> availableQualities; // 360p, 720p, 1080p
  final String? transcriptUrl;

  const VideoContent({
    required super.id,
    required super.title,
    required super.durationMinutes,
    required super.order,
    required this.videoUrl,
    this.thumbnailUrl,
    this.subtitlesUrl,
    required this.videoLengthSeconds,
    this.availableQualities = const ['720p'],
    this.transcriptUrl,
  }) : super(type: ContentType.video);

  @override
  List<Object?> get props => [
        ...super.props,
        videoUrl,
        thumbnailUrl,
        subtitlesUrl,
        videoLengthSeconds,
        availableQualities,
        transcriptUrl,
      ];
}

/// Quiz content block
class QuizContent extends LessonContent {
  final List<QuizQuestion> questions;
  final int passingScore; // Percentage (0-100)
  final bool allowRetry;
  final int? maxAttempts;
  final int xpReward;

  const QuizContent({
    required super.id,
    required super.title,
    required super.durationMinutes,
    required super.order,
    required this.questions,
    this.passingScore = 70,
    this.allowRetry = true,
    this.maxAttempts,
    this.xpReward = 50,
  }) : super(type: ContentType.quiz);

  int get totalQuestions => questions.length;

  @override
  List<Object?> get props => [
        ...super.props,
        questions,
        passingScore,
        allowRetry,
        maxAttempts,
        xpReward,
      ];
}

/// Quiz question model
class QuizQuestion extends Equatable {
  final String id;
  final String question;
  final QuestionType type;
  final List<String> options;
  final dynamic correctAnswer; // Can be String or List<String> for multiple choice
  final String? explanation;
  final int points;

  const QuizQuestion({
    required this.id,
    required this.question,
    required this.type,
    required this.options,
    required this.correctAnswer,
    this.explanation,
    this.points = 1,
  });

  bool isCorrect(dynamic answer) {
    if (type == QuestionType.multipleChoice) {
      final correctList = correctAnswer as List<String>;
      final answerList = answer as List<String>;
      return correctList.length == answerList.length &&
          correctList.every((e) => answerList.contains(e));
    }
    return correctAnswer == answer;
  }

  @override
  List<Object?> get props => [
        id,
        question,
        type,
        options,
        correctAnswer,
        explanation,
        points,
      ];
}

enum QuestionType {
  singleChoice,
  multipleChoice,
  trueFalse,
  fillInBlank,
}

/// Text content block
class TextContent extends LessonContent {
  final String content; // Markdown or HTML
  final List<String>? imageUrls;
  final bool hasInteractiveElements;
  final String? audioNarrationUrl;

  const TextContent({
    required super.id,
    required super.title,
    required super.durationMinutes,
    required super.order,
    required this.content,
    this.imageUrls,
    this.hasInteractiveElements = false,
    this.audioNarrationUrl,
  }) : super(type: ContentType.text);

  @override
  List<Object?> get props => [
        ...super.props,
        content,
        imageUrls,
        hasInteractiveElements,
        audioNarrationUrl,
      ];
}

/// Game/Interactive content block
class GameContent extends LessonContent {
  final GameType gameType;
  final String gameUrl; // Web URL or asset path
  final Map<String, dynamic> gameConfig;
  final int xpReward;
  final List<String> objectives;

  const GameContent({
    required super.id,
    required super.title,
    required super.durationMinutes,
    required super.order,
    required this.gameType,
    required this.gameUrl,
    required this.gameConfig,
    this.xpReward = 100,
    this.objectives = const [],
  }) : super(type: ContentType.game);

  @override
  List<Object?> get props => [
        ...super.props,
        gameType,
        gameUrl,
        gameConfig,
        xpReward,
        objectives,
      ];
}

enum GameType {
  puzzle,
  matching,
  dragAndDrop,
  simulation,
  adventure,
}

/// Complete lesson with all content blocks
class LessonWithContent extends Equatable {
  final String lessonId;
  final String title;
  final String description;
  final List<LessonContent> contentBlocks;
  final int estimatedMinutes;
  final List<String> learningObjectives;
  final List<String> prerequisites;

  const LessonWithContent({
    required this.lessonId,
    required this.title,
    required this.description,
    required this.contentBlocks,
    required this.estimatedMinutes,
    required this.learningObjectives,
    this.prerequisites = const [],
  });

  int get totalXP {
    int xp = 0;
    for (final block in contentBlocks) {
      if (block is QuizContent) {
        xp += block.xpReward;
      } else if (block is GameContent) {
        xp += block.xpReward;
      }
    }
    return xp;
  }

  int get videoCount =>
      contentBlocks.where((b) => b.type == ContentType.video).length;
  int get quizCount =>
      contentBlocks.where((b) => b.type == ContentType.quiz).length;
  int get textCount =>
      contentBlocks.where((b) => b.type == ContentType.text).length;
  int get gameCount =>
      contentBlocks.where((b) => b.type == ContentType.game).length;

  @override
  List<Object?> get props => [
        lessonId,
        title,
        description,
        contentBlocks,
        estimatedMinutes,
        learningObjectives,
        prerequisites,
      ];
}
