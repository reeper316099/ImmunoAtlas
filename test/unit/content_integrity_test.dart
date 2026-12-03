/// The real authored content. With no entries yet, these pass trivially; they bite as content arrives.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/domain/graph/lineage_layout.dart';
import 'package:immunoatlas/domain/models/entry.dart';
import 'package:immunoatlas/domain/quiz/generator.dart';
import 'package:immunoatlas/domain/search/search_index.dart';

import '../../tool/src/content_files.dart';

/// Runs integrity tests.
void main() {
  final bundle = parseContent('.');
  final keys = {for (final c in bundle.citations) c.key};
  final ids = {for (final e in bundle.entries) e.id};

  test('every fact is cited with a key from sources.yaml', () {
    for (final f in bundle.entries.expand((e) => e.facts)) {
      expect(f.citations, isNotEmpty, reason: f.id);
      expect(keys.containsAll(f.citations), isTrue, reason: f.id);
    }
  });
  test('every relation resolves', () {
    for (final e in bundle.entries) {
      expect(ids.containsAll(e.relations.map((r) => r.target)), isTrue, reason: e.id);
    }
  });
  test('every title finds its own entry first', () {
    final index = SearchIndex(bundle.entries);
    for (final e in bundle.entries) {
      expect(index.search(e.title).first.entry.id, e.id);
    }
  });
  test('lineage lays out and quizzes generate', () {
    layoutLineage({
      for (final e in bundle.entries)
        if (e.type == EntryType.cell)
          e.id: [
            for (final r in e.relations)
              if (r.type == RelationType.derivesFrom) r.target,
          ],
    });
    generateQuestions(bundle, seed: 1);
  });
}
