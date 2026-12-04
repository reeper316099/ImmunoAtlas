/// Timings on the real content. Off by default; run with PERF=1. These are debug-mode (JIT) numbers.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/domain/search/search_index.dart';

import '../support/app_harness.dart';

/// Prints the median of [runs] timings of [work] in milliseconds.
void measure(String label, void Function() work, {int runs = 51}) {
  final times = [
    for (var i = 0; i < runs; i++)
      () {
        final watch = Stopwatch()..start();
        work();
        return watch.elapsedMicroseconds / 1000;
      }(),
  ]..sort();
  // ignore: avoid_print
  print('$label: median ${times[runs ~/ 2].toStringAsFixed(2)} ms, worst ${times.last.toStringAsFixed(2)} ms');
}

/// Measures loading, indexing and searching.
void main() {
  test('timings', () {
    final content = realContent();
    measure('parse content', realContent);
    measure('build search index', () => SearchIndex(content.entries));
    final index = SearchIndex(content.entries);
    for (final query in ['mhc ii', 'macrophage', 'how do antibodies work']) {
      measure('search "$query"', () => index.search(query));
    }
  }, skip: Platform.environment['PERF'] != '1');
}
