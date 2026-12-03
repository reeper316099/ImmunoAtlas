/// Everything the app ships, parsed from the compiled JSON.
library;

import 'diagram.dart';
import 'entry.dart';
import 'reader.dart';
import 'study.dart';

/// The full content set.
class ContentBundle {
  const ContentBundle({
    required this.citations,
    required this.entries,
    required this.diagrams,
    required this.flashcards,
    required this.questions,
    required this.walkthroughs,
    required this.ontologyIds,
    required this.quizRules,
  });

  final List<Citation> citations;
  final List<Entry> entries;
  final List<Diagram> diagrams;
  final List<Flashcard> flashcards;
  final List<Question> questions;
  final List<Walkthrough> walkthroughs;
  final List<String> ontologyIds;
  final List<QuizRule> quizRules;

  /// Parses a decoded bundle; throws [ContentFormatException] on any shape problem.
  factory ContentBundle.fromJson(Object? json) => Reader.object(
    json,
    'content',
    (r) => ContentBundle(
      citations: r.objects('citations', Citation.read),
      entries: r.objects('entries', Entry.read),
      diagrams: r.objects('diagrams', Diagram.read),
      flashcards: r.objects('flashcards', Flashcard.read),
      questions: r.objects('questions', Question.read),
      walkthroughs: r.objects('walkthroughs', Walkthrough.read),
      ontologyIds: r.strings('ontologyIds'),
      quizRules: r.objects('quizRules', QuizRule.read),
    ),
  );
}
