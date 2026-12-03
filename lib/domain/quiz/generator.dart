/// Builds multiple-choice questions from cited relations. It writes no new claims: the stem is a fixed
/// template, and the explanation is the supporting facts word for word.
library;

import 'dart:math';

import '../graph/relations.dart';
import '../models/bundle.dart';
import '../models/entry.dart';
import '../models/study.dart';

/// Number of wrong options aimed for, and the fewest accepted.
const int wantedDistractors = 3;
const int minDistractors = 2;

/// Relations where "A to B" and "B to C" make "A to C" true as well.
const Set<RelationType> _transitive = {RelationType.derivesFrom, RelationType.partOf, RelationType.locatedIn};

/// Question wording for each relation type.
String stemFor(RelationType type, String target) => switch (type) {
  RelationType.derivesFrom => 'Which of these derives from: $target?',
  RelationType.produces => 'Which of these produces: $target?',
  RelationType.recognizes => 'Which of these recognizes: $target?',
  RelationType.presentsTo => 'Which of these presents antigen to: $target?',
  RelationType.activates => 'Which of these activates: $target?',
  RelationType.locatedIn => 'Which of these is located in: $target?',
  RelationType.partOf => 'Which of these is part of: $target?',
};

/// Generates one question per correct entry for every quiz rule. Same content and seed, same questions.
List<Question> generateQuestions(ContentBundle bundle, {required int seed}) {
  final random = Random(seed);
  final entries = [...bundle.entries]..sort((a, b) => a.id.compareTo(b.id));
  final byId = {for (final e in entries) e.id: e};
  final rules = [...bundle.quizRules]
    ..sort((a, b) => '${a.type.name} ${a.target}'.compareTo('${b.type.name} ${b.target}'));
  final questions = <Question>[];

  for (final rule in rules) {
    final target = byId[rule.target];
    if (target == null) continue;
    final links = {
      for (final e in entries)
        e.id: [
          for (final r in e.relations)
            if (r.type == rule.type) r.target,
        ],
    };
    // Anything that has the relation directly or by chain is correct, so it can never be a wrong option.
    final correct = {
      for (final e in entries)
        if ((_transitive.contains(rule.type) ? ancestors(e.id, links) : {...?links[e.id]}).contains(rule.target)) e.id,
    };

    for (final answer in entries) {
      final support = [
        for (final r in answer.relations)
          if (r.type == rule.type && r.target == rule.target) ...r.factIds,
      ];
      if (support.isEmpty) continue;
      final candidates = [
        for (final e in entries)
          if (e.type == answer.type && !correct.contains(e.id) && e.id != rule.target) e,
      ];
      if (candidates.length < minDistractors) continue;
      final distractors = _closest(answer, candidates, random);
      final options = [answer, ...distractors]..shuffle(random);
      final statements = {
        for (final e in entries)
          for (final f in e.facts) f.id: f.statement,
      };
      questions.add(
        Question(
          id: 't.${rule.type.name.toLowerCase()}.${rule.target}.${answer.id}',
          stem: stemFor(rule.type, target.title),
          body: MultipleChoice([for (final o in options) o.title], options.indexOf(answer)),
          entryIds: [answer.id, target.id],
          factIds: support,
          explanation: [for (final id in support) ?statements[id]].join(' '),
          source: Origin.templated,
        ),
      );
    }
  }
  return questions;
}

/// Prefers wrong options that resemble the answer (shared tags or relation targets), breaking ties at random.
List<Entry> _closest(Entry answer, List<Entry> candidates, Random random) {
  final tags = answer.tags.toSet();
  final targets = answer.relations.map((r) => r.target).toSet();
  int likeness(Entry e) =>
      e.tags.where(tags.contains).length + e.relations.where((r) => targets.contains(r.target)).length;
  final shuffled = [...candidates]..shuffle(random);
  // Sort by likeness, keeping the shuffled order among equals.
  final order = [for (final (i, e) in shuffled.indexed) (score: likeness(e), at: i, entry: e)]
    ..sort((a, b) => a.score != b.score ? b.score.compareTo(a.score) : a.at.compareTo(b.at));
  return [for (final o in order.take(wantedDistractors)) o.entry];
}
