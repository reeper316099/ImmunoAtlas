/// SM-2 spaced repetition (P. A. Wozniak, super-memory.com/english/ol/sm2.htm). Rules in ALGORITHMS.md.
library;

import 'dart:math';

/// The four review buttons and the SM-2 quality (0-5) each one stands for.
enum Rating {
  again(1),
  hard(3),
  good(4),
  easy(5);

  const Rating(this.quality);

  final int quality;
}

/// A local calendar date as a day number, so daylight-saving changes cannot shift due dates.
int dayNumber(DateTime local) =>
    DateTime.utc(local.year, local.month, local.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

/// Scheduling state of one card.
class CardState {
  const CardState({this.ease = startEase, this.repetitions = 0, this.intervalDays = 0, this.dueDay = 0});

  /// Easiness factor in hundredths (250 means 2.5), so interval arithmetic stays exact.
  final int ease;
  final int repetitions, intervalDays, dueDay;

  static const int startEase = 250;
  static const int minEase = 130;
}

/// The longest interval we schedule (our own cap, about 100 years).
const int maxIntervalDays = 36500;

/// Result of one review.
typedef Review = ({CardState state, bool repeatThisSession});

/// Applies one scheduled review. Same-session repeats must not call this again.
Review review(CardState card, Rating rating, int today) {
  final q = rating.quality;
  var ease = card.ease;
  var repetitions = 0;
  var interval = 1;
  if (q >= 3) {
    // EF' = EF + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02)), here in hundredths.
    ease = max(CardState.minEase, card.ease + 10 - (5 - q) * (8 + (5 - q) * 2));
    repetitions = card.repetitions + 1;
    interval = switch (repetitions) {
      1 => 1,
      2 => 6,
      // Round up: ceil(previous interval * EF).
      _ => min(maxIntervalDays, (card.intervalDays * ease + 99) ~/ 100),
    };
  }
  return (
    state: CardState(ease: ease, repetitions: repetitions, intervalDays: interval, dueDay: today + interval),
    repeatThisSession: q < 4,
  );
}
