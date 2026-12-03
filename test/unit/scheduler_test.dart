/// SM-2 checked against sequences worked out by hand.
library;

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/domain/srs/scheduler.dart';

/// Reviews a new card with each rating in turn and returns (ease, repetitions, interval) after each.
List<(int, int, int)> run(List<Rating> ratings) {
  var card = const CardState();
  return [
    for (final r in ratings)
      () {
        card = review(card, r, 0).state;
        return (card.ease, card.repetitions, card.intervalDays);
      }(),
  ];
}

/// Runs scheduler tests.
void main() {
  test('good every time: 1, 6, then times 2.5 rounded up', () {
    expect(run(List.filled(5, Rating.good)), [(250, 1, 1), (250, 2, 6), (250, 3, 15), (250, 4, 38), (250, 5, 95)]);
  });

  test('easy raises ease by 0.10', () {
    // 6 * 2.8 = 16.8 -> 17; 17 * 2.9 = 49.3 -> 50
    expect(run(List.filled(4, Rating.easy)), [(260, 1, 1), (270, 2, 6), (280, 3, 17), (290, 4, 50)]);
  });

  test('hard lowers ease by 0.14', () {
    // ease 2.36, 2.22, 2.08: 6 * 2.08 = 12.48 -> 13
    expect(run(List.filled(3, Rating.hard)), [(236, 1, 1), (222, 2, 6), (208, 3, 13)]);
  });

  test('again restarts the sequence and keeps ease', () {
    final steps = run([Rating.good, Rating.good, Rating.easy, Rating.again, Rating.good, Rating.good]);
    expect(steps[2], (260, 3, 16));
    expect(steps.sublist(3), [(260, 0, 1), (260, 1, 1), (260, 2, 6)]);
  });

  test('ease never goes below 1.3', () {
    expect(run(List.filled(20, Rating.hard)).last.$1, CardState.minEase);
  });

  test('exact arithmetic: 10 days at ease 1.3 is 13, not 14', () {
    const card = CardState(ease: 144, repetitions: 3, intervalDays: 10);
    expect(review(card, Rating.hard, 0).state.intervalDays, 13);
  });

  test('due day and same-session repeat', () {
    expect(review(const CardState(), Rating.good, 100).state.dueDay, 101);
    expect(
      [for (final r in Rating.values) review(const CardState(), r, 0).repeatThisSession],
      [true, true, false, false],
    );
  });

  test('calendar days are one apart across a daylight-saving change', () {
    expect(dayNumber(DateTime(2026, 3, 9, 0, 30)) - dayNumber(DateTime(2026, 3, 8, 23, 30)), 1);
  });

  test('property: intervals stay positive and never shrink between successful reviews', () {
    for (var seed = 0; seed < 500; seed++) {
      final r = Random(seed);
      var card = const CardState();
      var previousSucceeded = false;
      for (var i = 0; i < 60; i++) {
        final rating = Rating.values[r.nextInt(Rating.values.length)];
        final next = review(card, rating, i).state;
        expect(next.intervalDays, inInclusiveRange(1, maxIntervalDays), reason: 'seed $seed');
        expect(next.ease, greaterThanOrEqualTo(CardState.minEase));
        final succeeded = rating != Rating.again;
        if (succeeded && previousSucceeded) {
          expect(next.intervalDays, greaterThanOrEqualTo(card.intervalDays), reason: 'seed $seed');
        }
        previousSucceeded = succeeded;
        card = next;
      }
    }
  });
}
