/// Tokenizer and ranking behaviour on a fixed, made-up content set, plus seeded random properties.
library;

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/domain/search/search_index.dart';
import 'package:immunoatlas/domain/search/tokenizer.dart';

import '../support/make.dart';

/// Runs search tests.
void main() {
  final fixed = [
    entry('zorb', title: 'Zorb cell', aliases: ['Z-lymph'], body: 'engulfs quibbles'),
    entry('quib', title: 'Quibble', body: 'eaten by the zorb cell zorb zorb zorb'),
    entry('tee', title: 'T-cell', body: 'nothing else'),
    entry('gam', title: 'Interferon-γ', body: 'a signal'),
    entry('mor', title: 'Mörk body', body: 'dark'),
  ];
  final index = SearchIndex(fixed);
  List<String> ids(String q) => [for (final h in index.search(q)) h.entry.id];

  group('tokenizer', () {
    test('case, accents and Greek letters', () {
      expect(words('Mörk IFN-γ'), ['mork', 'ifn', 'gamma']);
      expect(words('Mörk'), ['mork']);
      expect(words('CD4+ cells'), ['cd4+', 'cells']);
    });
    test('hyphen and space spellings agree', () {
      expect(compactKey('T-cell'), compactKey('T cell'));
      expect(joinedForms('T-cell'), ['tcell']);
      expect(joinedForms('T cell'), ['tcell']);
    });
  });

  group('ranking', () {
    test('exact title beats a document that repeats the words', () {
      expect(ids('zorb cell'), ['zorb', 'quib', 'tee']);
      expect(index.search('zorb cell').first.tier, MatchTier.exactTitle);
    });
    test('exact alias is second tier', () {
      expect(ids('z lymph').first, 'zorb');
      expect(index.search('Z-LYMPH').first.tier, MatchTier.exactAlias);
    });
    test('every spelling of a hyphenated title finds it first', () {
      for (final q in ['T-cell', 'T cell', 'tcell', 't CELL']) {
        expect(ids(q).first, 'tee', reason: q);
      }
    });
    test('accents and Greek', () {
      expect(ids('mork body').first, 'mor');
      expect(ids('interferon gamma').first, 'gam');
    });
    test('title matches outrank body matches', () => expect(ids('quibble').first, 'quib'));
    test('half-typed last word', () => expect(ids('quib'), contains('quib')));
    test('one typo is forgiven from five letters', () {
      expect(ids('quibbel').first, 'quib');
      expect(ids('qubble'), contains('quib'));
      expect(ids('qwxxble'), isEmpty);
      expect(ids('zorp'), isEmpty);
    });
    test('empty and unmatched queries', () {
      expect(ids('  --  '), isEmpty);
      expect(ids('xylophone'), isEmpty);
    });
    test('explains the match', () {
      expect(index.search('engulfs').single.matches['engulfs'], {SearchField.body});
    });
  });

  test('withinOneEdit', () {
    for (final (a, b) in [('abcde', 'abde'), ('abcde', 'abxcde'), ('abcde', 'abxde'), ('abcde', 'abdce')]) {
      expect(withinOneEdit(a, b), isTrue, reason: '$a $b');
    }
    expect(withinOneEdit('abcde', 'acbed'), isFalse);
    expect(withinOneEdit('abc', 'abcde'), isFalse);
  });

  group('properties over 200 random content sets', () {
    const vocabulary = ['alpha', 'beta', 'gamma', 'delta', 'cell', 'node', 'factor', 'receptor'];
    String phrase(Random r, int max) =>
        List.generate(1 + r.nextInt(max), (_) => vocabulary[r.nextInt(vocabulary.length)]).join(' ');

    test('an exact title ranks first, and order does not depend on input order', () {
      for (var seed = 0; seed < 200; seed++) {
        final r = Random(seed);
        final titles = <String, String>{};
        for (var i = 0; i < 12; i++) {
          final t = phrase(r, 3);
          titles[compactKey(t)] = t;
        }
        final entries = [
          for (final (i, t) in titles.values.indexed)
            entry('e$i', title: t, body: phrase(r, 30), aliases: [phrase(r, 2)]),
        ];
        final a = SearchIndex(entries);
        final b = SearchIndex([...entries]..shuffle(r));
        for (final e in entries) {
          final hits = a.search(e.title);
          expect(hits.first.entry.id, e.id, reason: 'seed $seed query ${e.title}');
          expect([for (final h in b.search(e.title)) h.entry.id], [for (final h in hits) h.entry.id]);
        }
      }
    });
  });
}
