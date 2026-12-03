/// Generated questions must have exactly one right option and cite real facts.
library;

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/domain/models/entry.dart';
import 'package:immunoatlas/domain/models/study.dart';
import 'package:immunoatlas/domain/quiz/generator.dart';
import 'package:immunoatlas/domain/quiz/grader.dart';

import '../support/make.dart';

/// A flat view of a question for comparisons.
String describe(Question q) => switch (q.body) {
  MultipleChoice(:final options, :final answer) => '${q.id}|${q.stem}|$options|$answer|${q.factIds}|${q.explanation}',
  _ => q.id,
};

/// Runs quiz tests.
void main() {
  const derives = RelationType.derivesFrom;
  final content = bundleOf(
    [
      entry('root'),
      entry('mid', relations: [(derives, 'root')]),
      entry('leaf', relations: [(derives, 'mid')]),
      for (var i = 0; i < 5; i++) entry('other$i'),
      entry('organ', type: EntryType.organ),
    ],
    const [QuizRule(type: derives, target: 'root')],
  );

  test('chained relations are never offered as wrong answers', () {
    for (var seed = 0; seed < 100; seed++) {
      final q = generateQuestions(content, seed: seed).single;
      final body = q.body;
      if (body is! MultipleChoice) fail('expected multiple choice');
      expect(body.options[body.answer], 'mid');
      expect(body.options, isNot(contains('leaf')), reason: 'leaf also derives from root');
      expect(body.options, isNot(contains('root')));
      expect(body.options, isNot(contains('organ')), reason: 'wrong options share the answer type');
      expect(body.options, hasLength(4));
      expect(q.factIds, ['mid.f1']);
      expect(q.explanation, 'Statement about mid.');
      expect(q.source, Origin.templated);
    }
  });

  test('same seed gives the same questions', () {
    expect(generateQuestions(content, seed: 7).map(describe), generateQuestions(content, seed: 7).map(describe));
    expect({for (var s = 0; s < 20; s++) describe(generateQuestions(content, seed: s).single)}.length, greaterThan(1));
  });

  test('no rule, no question; too few wrong options, no question', () {
    expect(generateQuestions(bundleOf(content.entries), seed: 1), isEmpty);
    final tiny = bundleOf(
      [
        entry('a', relations: [(derives, 'b')]),
        entry('b'),
        entry('c'),
      ],
      const [QuizRule(type: derives, target: 'b')],
    );
    expect(generateQuestions(tiny, seed: 1), isEmpty);
  });

  test('property: exactly one option is correct and all facts exist', () {
    for (var seed = 0; seed < 300; seed++) {
      final r = Random(seed);
      final type = RelationType.values[r.nextInt(RelationType.values.length)];
      // Links only point to earlier ids, so there are no loops.
      final entries = [
        for (var i = 0; i < 10; i++)
          entry(
            'e$i',
            relations: [
              for (var j = 0; j < i; j++)
                if (r.nextInt(6) == 0) (type, 'e$j'),
            ],
          ),
      ];
      final rules = [
        for (final target in {for (final e in entries) ...e.relations.map((x) => x.target)})
          QuizRule(type: type, target: target),
      ];
      final facts = {for (final e in entries) ...e.facts.map((f) => f.id)};
      bool reaches(String from, String to) => entries
          .firstWhere((e) => e.id == from)
          .relations
          .any((x) => x.target == to || (_chains(type) && reaches(x.target, to)));
      for (final q in generateQuestions(bundleOf(entries, rules), seed: seed)) {
        final body = q.body;
        if (body is! MultipleChoice) fail('expected multiple choice');
        final target = q.entryIds.last;
        expect(body.options.where((o) => reaches(o, target)), [
          body.options[body.answer],
        ], reason: 'seed $seed ${q.id}');
        expect(body.options.toSet(), hasLength(body.options.length));
        expect(facts.containsAll(q.factIds) && q.factIds.isNotEmpty, isTrue);
      }
    }
  });

  test('grader', () {
    Question ask(QuestionBody body) => Question(
      id: 'q',
      stem: 's',
      body: body,
      entryIds: const [],
      factIds: const [],
      explanation: 'e',
      source: Origin.authored,
    );
    expect(grade(ask(const MultipleChoice(['a', 'b'], 1)), const Choice(1)), (correct: 1, total: 1));
    expect(grade(ask(const TrueFalse(true)), const Verdict(false)), (correct: 0, total: 1));
    expect(grade(ask(const Match([('a', '1'), ('b', '2')])), const Pairing({'a': '1', 'b': '1'})), (
      correct: 1,
      total: 2,
    ));
    expect(grade(ask(const LabelDiagram('d')), const Pairing({'x': 'X'}), labels: {'x': 'X'}), (correct: 1, total: 1));
    expect(() => grade(ask(const TrueFalse(true)), const Choice(0)), throwsArgumentError);
  });
}

/// Mirrors which relation types chain, written out separately so the test does not trust the code under test.
bool _chains(RelationType t) =>
    t == RelationType.derivesFrom || t == RelationType.partOf || t == RelationType.locatedIn;
