/// Marks quiz answers.
library;

import '../models/study.dart';

/// What the learner submitted.
sealed class Answer {
  const Answer();
}

/// A chosen option index.
final class Choice extends Answer {
  const Choice(this.index);

  final int index;
}

/// A true or false verdict.
final class Verdict extends Answer {
  const Verdict(this.value);

  final bool value;
}

/// Pairings: left to right for matching, element id to label for diagrams.
final class Pairing extends Answer {
  const Pairing(this.pairs);

  final Map<String, String> pairs;
}

/// How many parts were right out of how many.
typedef Grade = ({int correct, int total});

/// Grades one answer. [labels] maps element id to correct label for diagram questions.
Grade grade(Question question, Answer answer, {Map<String, String> labels = const {}}) {
  Grade whole(bool right) => (correct: right ? 1 : 0, total: 1);
  Grade parts(Map<String, String> key, Map<String, String> given) =>
      (correct: key.entries.where((e) => given[e.key] == e.value).length, total: key.length);
  return switch ((question.body, answer)) {
    (MultipleChoice(answer: final right), Choice(:final index)) => whole(index == right),
    (TrueFalse(answer: final right), Verdict(:final value)) => whole(value == right),
    (Match(:final pairs), Pairing(pairs: final given)) => parts({for (final p in pairs) p.$1: p.$2}, given),
    (LabelDiagram(), Pairing(pairs: final given)) => parts(labels, given),
    _ => throw ArgumentError('answer type does not fit question "${question.id}"'),
  };
}
