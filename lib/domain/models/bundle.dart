/// Everything the app ships, parsed from the compiled JSON.
library;

import 'diagram.dart';
import 'entry.dart';
import 'reader.dart';
import 'study.dart';
import 'topic.dart';

/// A term imported from the Cell Ontology (CC BY 4.0); its wording is quoted, not ours.
class OntologyTerm {
  const OntologyTerm({required this.id, required this.label, this.definition});

  final String id, label;
  final String? definition;

  /// Parses one term.
  factory OntologyTerm.read(Reader r) =>
      OntologyTerm(id: r.string('id'), label: r.string('label'), definition: r.optionalString('definition'));
}

/// The full content set.
class ContentBundle {
  const ContentBundle({
    required this.citations,
    required this.entries,
    required this.diagrams,
    required this.topics,
    required this.flashcards,
    required this.questions,
    required this.walkthroughs,
    required this.ontology,
    required this.quizRules,
  });

  final List<Citation> citations;
  final List<Entry> entries;
  final List<Diagram> diagrams;
  final List<Topic> topics;
  final List<Flashcard> flashcards;
  final List<Question> questions;
  final List<Walkthrough> walkthroughs;
  final List<OntologyTerm> ontology;
  final List<QuizRule> quizRules;

  /// Parses a decoded bundle; throws [ContentFormatException] on any shape problem.
  factory ContentBundle.fromJson(Object? json) => Reader.object(
    json,
    'content',
    (r) => ContentBundle(
      citations: r.objects('citations', Citation.read),
      entries: r.objects('entries', Entry.read),
      diagrams: r.objects('diagrams', Diagram.read),
      topics: r.objects('topics', Topic.read)..sort((a, b) => a.order.compareTo(b.order)),
      flashcards: r.objects('flashcards', Flashcard.read),
      questions: r.objects('questions', Question.read),
      walkthroughs: r.objects('walkthroughs', Walkthrough.read),
      ontology: r.objects('ontology', OntologyTerm.read),
      quizRules: r.objects('quizRules', QuizRule.read),
    ),
  );
}
