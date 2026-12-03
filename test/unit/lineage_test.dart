/// Lineage layout: deterministic, no overlaps, extra parents kept.
library;

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/domain/graph/lineage_layout.dart';

/// Runs layout tests.
void main() {
  test('parents sit midway above their children', () {
    final out = layoutLineage({
      'root': [],
      'a': ['root'],
      'b': ['root'],
      'a1': ['a'],
      'a2': ['a', 'b'],
    });
    expect(out.nodes, [
      (id: 'root', x: 1.25, depth: 0),
      (id: 'a', x: 0.5, depth: 1),
      (id: 'b', x: 2.0, depth: 1),
      (id: 'a1', x: 0.0, depth: 2),
      (id: 'a2', x: 1.0, depth: 2),
    ]);
    expect(out.extraEdges, [(parent: 'b', child: 'a2')]);
  });

  test('loops are refused', () {
    expect(
      () => layoutLineage({
        'a': ['b'],
        'b': ['a'],
      }),
      throwsArgumentError,
    );
  });

  test('property: nodes in a row are at least one column apart, whatever the input order', () {
    for (var seed = 0; seed < 300; seed++) {
      final r = Random(seed);
      final parents = {
        for (var i = 0; i < 40; i++) 'n$i': [if (i > 0 && r.nextInt(10) > 0) 'n${r.nextInt(i)}'],
      };
      final out = layoutLineage(parents);
      expect(out.nodes, hasLength(40));
      for (var i = 1; i < out.nodes.length; i++) {
        final a = out.nodes[i - 1];
        final b = out.nodes[i];
        if (a.depth == b.depth) expect(b.x - a.x, greaterThanOrEqualTo(1), reason: 'seed $seed');
      }
      final shuffled = Map.fromEntries(parents.entries.toList()..shuffle(r));
      expect(layoutLineage(shuffled).nodes, out.nodes);
    }
  });
}
