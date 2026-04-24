// lib/data/models/models.dart
//
// Data models. We use Hive for persistence with typed adapters.
// To regenerate the *.g.dart adapters (required before first run):
//
//   dart run build_runner build --delete-conflicting-outputs
//
// The adapters are generated into this file's siblings; they are not
// included in version control in this MVP scaffold to keep the bundle
// lean. See README for regeneration instructions.

import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'models.g.dart'; // generated

const _uuid = Uuid();

@HiveType(typeId: 10)
enum SessionMode {
  @HiveField(0) practice,
  @HiveField(1) exam,
}

@HiveType(typeId: 11)
enum SessionStatus {
  @HiveField(0) draft,
  @HiveField(1) inProgress,
  @HiveField(2) completed,
  @HiveField(3) exported,
}

@HiveType(typeId: 12)
enum QuestionType {
  @HiveField(0) mcq,
  @HiveField(1) shortAnswer,
  @HiveField(2) essay,
  @HiveField(3) unknown,
}

@HiveType(typeId: 1)
class Session extends HiveObject {
  @HiveField(0) final String id;
  @HiveField(1) String title;
  @HiveField(2) final DateTime createdAt;
  @HiveField(3) DateTime updatedAt;
  @HiveField(4) SessionMode mode;
  @HiveField(5) List<Question> questions;
  @HiveField(6) List<String> sourceImagePaths;
  @HiveField(7) SessionStatus status;
  @HiveField(8) int? timeLimitSeconds;

  Session({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.mode,
    required this.questions,
    required this.sourceImagePaths,
    required this.status,
    this.timeLimitSeconds,
  });

  factory Session.create({
    required String title,
    SessionMode mode = SessionMode.practice,
  }) {
    final now = DateTime.now();
    return Session(
      id: _uuid.v4(),
      title: title,
      createdAt: now,
      updatedAt: now,
      mode: mode,
      questions: [],
      sourceImagePaths: [],
      status: SessionStatus.draft,
    );
  }

  int get answeredCount => questions.where((q) => q.answer?.isFinal == true).length;
  double get progress => questions.isEmpty ? 0.0 : answeredCount / questions.length;
}

@HiveType(typeId: 2)
class Question extends HiveObject {
  @HiveField(0) final String id;
  @HiveField(1) int index;
  @HiveField(2) String rawText;
  @HiveField(3) String displayText;
  @HiveField(4) double ocrConfidence;
  @HiveField(5) Answer? answer;
  @HiveField(6) QuestionType type;
  @HiveField(7) bool needsReview;

  Question({
    required this.id,
    required this.index,
    required this.rawText,
    required this.displayText,
    required this.ocrConfidence,
    this.answer,
    this.type = QuestionType.unknown,
    this.needsReview = false,
  });

  factory Question.create({
    required int index,
    required String rawText,
    required String displayText,
    double ocrConfidence = 1.0,
    QuestionType type = QuestionType.unknown,
    bool needsReview = false,
  }) {
    return Question(
      id: _uuid.v4(),
      index: index,
      rawText: rawText,
      displayText: displayText,
      ocrConfidence: ocrConfidence,
      type: type,
      needsReview: needsReview,
    );
  }
}

@HiveType(typeId: 3)
class Answer extends HiveObject {
  @HiveField(0) final String id;
  @HiveField(1) String text;
  @HiveField(2) DateTime createdAt;
  @HiveField(3) DateTime updatedAt;
  @HiveField(4) double sttConfidence;
  @HiveField(5) bool isFinal;
  @HiveField(6) String? audioPath;

  Answer({
    required this.id,
    required this.text,
    required this.createdAt,
    required this.updatedAt,
    required this.sttConfidence,
    required this.isFinal,
    this.audioPath,
  });

  factory Answer.create({
    required String text,
    double sttConfidence = 0.0,
    bool isFinal = false,
  }) {
    final now = DateTime.now();
    return Answer(
      id: _uuid.v4(),
      text: text,
      createdAt: now,
      updatedAt: now,
      sttConfidence: sttConfidence,
      isFinal: isFinal,
    );
  }
}
