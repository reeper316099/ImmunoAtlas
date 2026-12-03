/// Decks, queues, statistics and CSV.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/domain/progress/progress.dart';
import 'package:immunoatlas/domain/srs/scheduler.dart';
import 'package:immunoatlas/domain/study/study.dart';

import '../support/app_harness.dart';

/// Runs study logic tests.
void main() {
  final bundle = realContent();

  test('export version matches pubspec', () {
    expect(File('pubspec.yaml').readAsStringSync(), contains('version: $appVersion+'));
  });

  test('every card and question is in some deck', () {
    final decks = decksOf(bundle);
    expect({for (final d in decks) ...d.cards.map((c) => c.id)}, {for (final c in bundle.flashcards) c.id});
    expect({for (final d in decks) ...d.questions.map((q) => q.id)}, {for (final q in bundle.questions) q.id});
  });

  test('flashcard backs are exactly their cited fact', () {
    final facts = {
      for (final e in bundle.entries)
        for (final f in e.facts) f.id: f.statement,
    };
    for (final c in bundle.flashcards) {
      expect(c.back, facts[c.factId], reason: c.id);
    }
  });

  test('queue puts due cards before new ones and caps new cards', () {
    final cards = bundle.flashcards;
    expect(sessionQueue(cards, const Progress(), 100), cards.take(newCardsPerSession));
    final later = const Progress().record(cards[0].id, Rating.good, 100);
    expect(sessionQueue(cards, later, 100).first, cards[1]);
    expect(sessionQueue(cards, later, 101).first, cards[0]);
  });

  test('statistics and streak', () {
    final cards = bundle.flashcards.take(2).toList();
    final p = const Progress()
        .record(cards[0].id, Rating.good, 10)
        .record(cards[0].id, Rating.good, 11)
        .record(cards[1].id, Rating.again, 11);
    expect(statsFor(cards, p), (total: 2, seen: 2, mastered: 1, reviews: 3, hard: 1));
    expect(streak(p, 11), 2);
    expect(streak(p, 12), 2);
    expect(streak(p, 13), 0);
  });

  test('CSV quotes fields, blocks formulas and states version and date', () {
    expect(csvField('a "b", c'), '"a ""b"", c"');
    expect(csvField('=1+1'), '"\'=1+1"');
    final lines = flashcardCsv(bundle, DateTime(2026, 12, 3)).trim().split('\r\n');
    expect(lines.first, contains('$appVersion flashcards, exported 2026-12-03'));
    expect(lines.length, bundle.flashcards.length + 2);
  });
}
