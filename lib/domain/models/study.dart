/// Flashcards, quiz questions and walkthroughs.
library;

import 'entry.dart';
import 'reader.dart';

enum Origin { authored, templated }

/// A two-sided study card.
class Flashcard {
  const Flashcard({
    required this.id,
    required this.entryId,
    required this.front,
    required this.back,
    required this.source,
    this.factId,
  });

  final String id, entryId, front, back;
  final String? factId;
  final Origin source;

  /// Parses one card.
  factory Flashcard.read(Reader r) => Flashcard(
    id: r.string('id'),
    entryId: r.string('entryId'),
    factId: r.optionalString('factId'),
    front: r.string('front'),
    back: r.string('back'),
    source: r.oneOf('source', Origin.values),
  );
}

/// The answerable part of a question; one subclass per question type.
sealed class QuestionBody {
  const QuestionBody();
}

/// Pick one option.
final class MultipleChoice extends QuestionBody {
  const MultipleChoice(this.options, this.answer);

  final List<String> options;
  final int answer;
}

/// Decide whether the stem is true.
final class TrueFalse extends QuestionBody {
  const TrueFalse(this.answer);

  final bool answer;
}

/// Put labels on a diagram's hotspots.
final class LabelDiagram extends QuestionBody {
  const LabelDiagram(this.diagramId);

  final String diagramId;
}

/// Match left items with right items; each pair is (left, right).
final class Match extends QuestionBody {
  const Match(this.pairs);

  final List<(String, String)> pairs;
}

enum QuestionType { mcq, trueFalse, labelDiagram, match }

/// One quiz question.
class Question {
  const Question({
    required this.id,
    required this.stem,
    required this.body,
    required this.entryIds,
    required this.factIds,
    required this.explanation,
    required this.source,
  });

  final String id, stem, explanation;
  final QuestionBody body;
  final List<String> entryIds, factIds;
  final Origin source;

  /// Parses one question, reading only the fields its type uses.
  factory Question.read(Reader r) {
    final body = switch (r.oneOf('type', QuestionType.values)) {
      QuestionType.mcq => MultipleChoice(r.strings('options'), r.integer('answer')),
      QuestionType.trueFalse => TrueFalse(r.boolean('answer')),
      QuestionType.labelDiagram => LabelDiagram(r.string('diagramId')),
      QuestionType.match => Match(r.objects('pairs', (p) => (p.string('left'), p.string('right')))),
    };
    return Question(
      id: r.string('id'),
      stem: r.string('stem'),
      body: body,
      entryIds: r.strings('entryIds'),
      factIds: r.strings('factIds'),
      explanation: r.string('explanation'),
      source: r.oneOf('source', Origin.values),
    );
  }
}

/// One screen of a walkthrough.
class WalkthroughStep {
  const WalkthroughStep({
    required this.text,
    required this.simplified,
    required this.factIds,
    required this.diagramId,
    required this.highlight,
    required this.seconds,
  });

  final String text, simplified, diagramId;
  final List<String> factIds, highlight;

  /// How long the step stays up during playback.
  final int seconds;

  /// Parses one step.
  factory WalkthroughStep.read(Reader r) => WalkthroughStep(
    text: r.string('text'),
    simplified: r.string('simplified'),
    factIds: r.strings('factIds'),
    diagramId: r.string('diagramId'),
    highlight: r.strings('highlight'),
    seconds: r.integer('seconds'),
  );
}

/// An ordered story told over diagrams.
class Walkthrough {
  const Walkthrough({required this.id, required this.title, required this.steps});

  final String id, title;
  final List<WalkthroughStep> steps;

  /// Parses one walkthrough file.
  factory Walkthrough.read(Reader r) =>
      Walkthrough(id: r.string('id'), title: r.string('title'), steps: r.objects('steps', WalkthroughStep.read));
}

/// A human statement that, among this app's entries, every one having relation [type] to [target] records it.
///
/// Quiz questions are only generated for such pairs: otherwise a "wrong" option might be true but unrecorded.
class QuizRule {
  const QuizRule({required this.type, required this.target});

  final RelationType type;
  final String target;

  /// Parses one rule.
  factory QuizRule.read(Reader r) => QuizRule(type: r.oneOf('type', RelationType.values), target: r.string('target'));
}
