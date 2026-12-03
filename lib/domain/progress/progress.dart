/// What the app remembers between launches.
library;

import '../models/reader.dart';
import '../srs/scheduler.dart';

/// One past review.
typedef ReviewRecord = ({String cardId, int day, Rating rating});

/// All saved progress. Version changes when the file layout changes.
class Progress {
  const Progress({this.cards = const {}, this.history = const [], this.darkMode});

  static const int version = 1;

  final Map<String, CardState> cards;
  final List<ReviewRecord> history;

  /// Null follows the operating system.
  final bool? darkMode;

  /// Returns a copy with one review scheduled and logged.
  Progress record(String cardId, Rating rating, int today) => Progress(
    cards: {...cards, cardId: review(cards[cardId] ?? const CardState(), rating, today).state},
    history: [...history, (cardId: cardId, day: today, rating: rating)],
    darkMode: darkMode,
  );

  /// Converts to JSON-safe values.
  Map<String, Object?> toJson() => {
    'version': version,
    'darkMode': darkMode,
    'cards': [
      for (final MapEntry(key: id, value: c) in cards.entries)
        {'id': id, 'ease': c.ease, 'repetitions': c.repetitions, 'intervalDays': c.intervalDays, 'dueDay': c.dueDay},
    ],
    'history': [
      for (final h in history) {'cardId': h.cardId, 'day': h.day, 'rating': h.rating.name},
    ],
  };

  /// Parses saved progress; throws [ContentFormatException] if anything is off.
  factory Progress.fromJson(Object? json) => Reader.object(json, 'progress', (r) {
    if (r.integer('version') != version) throw ContentFormatException('progress: unknown version');
    final dark = r.raw('darkMode');
    return Progress(
      darkMode: dark is bool ? dark : null,
      cards: Map.fromEntries(
        r.objects(
          'cards',
          (c) => MapEntry(
            c.string('id'),
            CardState(
              ease: c.integer('ease'),
              repetitions: c.integer('repetitions'),
              intervalDays: c.integer('intervalDays'),
              dueDay: c.integer('dueDay'),
            ),
          ),
        ),
      ),
      history: r.objects(
        'history',
        (h) => (cardId: h.string('cardId'), day: h.integer('day'), rating: h.oneOf('rating', Rating.values)),
      ),
    );
  });
}
