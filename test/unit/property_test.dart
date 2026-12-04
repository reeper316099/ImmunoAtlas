/// Randomised checks (fixed seeds, so failures repeat) for scheduling, playback, history, saving and CSV.
library;

import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/domain/navigation/history.dart';
import 'package:immunoatlas/domain/progress/progress.dart';
import 'package:immunoatlas/domain/srs/scheduler.dart';
import 'package:immunoatlas/domain/study/study.dart';
import 'package:immunoatlas/domain/walkthrough/timeline.dart';

/// Runs the property tests.
void main() {
  test('any review sequence keeps ease and interval in range and survives saving', () {
    for (var seed = 0; seed < 200; seed++) {
      final r = Random(seed);
      var progress = const Progress();
      var day = 20000;
      for (var i = 0; i < 40; i++) {
        progress = progress.record('c${r.nextInt(3)}', Rating.values[r.nextInt(4)], day);
        for (final c in progress.cards.values) {
          expect(c.ease, greaterThanOrEqualTo(CardState.minEase), reason: 'seed $seed');
          expect(c.intervalDays, inInclusiveRange(1, maxIntervalDays), reason: 'seed $seed');
        }
        day += r.nextInt(5);
      }
      final text = jsonEncode(progress.toJson());
      expect(jsonEncode(Progress.fromJson(jsonDecode(text)).toJson()), text, reason: 'seed $seed');
    }
  });

  test('a timeline never leaves its range', () {
    for (var seed = 0; seed < 200; seed++) {
      final r = Random(seed);
      final durations = [for (var i = 0; i <= r.nextInt(6); i++) Duration(seconds: 1 + r.nextInt(9))];
      final timeline = Timeline(durations);
      var s = const TimelineState();
      for (var i = 0; i < 60; i++) {
        s = switch (r.nextInt(5)) {
          0 => timeline.play(s),
          1 => timeline.pause(s),
          2 => timeline.next(s),
          3 => timeline.previous(s),
          _ => timeline.advance(s, Duration(milliseconds: r.nextInt(20000))),
        };
        expect(s.step, inInclusiveRange(0, durations.length - 1), reason: 'seed $seed');
        expect(s.elapsed, lessThanOrEqualTo(durations[s.step]), reason: 'seed $seed');
        expect(timeline.progress(s), inInclusiveRange(0, 1), reason: 'seed $seed');
      }
    }
  });

  test('history behaves like a list with a cursor', () {
    for (var seed = 0; seed < 200; seed++) {
      final r = Random(seed);
      final history = History(0);
      var items = [0];
      var at = 0;
      for (var i = 0; i < 60; i++) {
        switch (r.nextInt(3)) {
          case 0:
            final next = r.nextInt(5);
            history.go(next);
            if (next != items[at]) {
              items = [...items.take(at + 1), next];
              at++;
            }
          case 1:
            history.back();
            at = max(0, at - 1);
          default:
            history.forward();
            at = min(items.length - 1, at + 1);
        }
        expect(history.current, items[at], reason: 'seed $seed');
        expect(history.canGoBack, at > 0, reason: 'seed $seed');
      }
    }
  });

  test('a CSV field is always quoted, reversible and never starts a formula', () {
    const alphabet = ['a', ' ', ',', '"', '\n', '\r', '\t', '=', '+', '-', '@', 'é'];
    for (var seed = 0; seed < 500; seed++) {
      final r = Random(seed);
      final value = [for (var i = 0; i < r.nextInt(12); i++) alphabet[r.nextInt(alphabet.length)]].join();
      final field = csvField(value);
      final inner = field.substring(1, field.length - 1);
      expect(field, allOf(startsWith('"'), endsWith('"')));
      expect(inner.replaceAll('""', ''), isNot(contains('"')), reason: 'seed $seed');
      expect(inner, isNot(matches(r'^[=+\-@\t\r]')), reason: 'seed $seed');
      expect(inner.replaceAll('""', '"'), endsWith(value), reason: 'seed $seed');
    }
  });
}
