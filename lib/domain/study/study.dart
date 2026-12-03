/// Decks, review queues, progress statistics and the flashcard CSV. No UI here.
library;

import '../models/bundle.dart';
import '../models/study.dart';
import '../progress/progress.dart';
import '../srs/scheduler.dart';

/// Shown in exports; a test keeps it equal to the version in pubspec.yaml.
const String appVersion = '0.1.0';

/// Most never-seen cards introduced in one session.
const int newCardsPerSession = 20;

/// A card counts as mastered once its next review is at least this many days away.
const int masteredIntervalDays = 6;

/// A set of cards and questions, one per topic.
typedef Deck = ({String id, String title, List<Flashcard> cards, List<Question> questions});

/// One deck per topic. An item belongs if the topic cites its fact or links its entry.
List<Deck> decksOf(ContentBundle bundle) => [
  for (final t in bundle.topics)
    () {
      final ids = {for (final b in t.blocks) ...b.ids};
      return (
        id: t.id,
        title: t.title,
        cards: [
          for (final c in bundle.flashcards)
            if (ids.contains(c.factId) || ids.contains(c.entryId)) c,
        ],
        questions: [
          for (final q in bundle.questions)
            if (q.factIds.any(ids.contains) || q.entryIds.any(ids.contains)) q,
        ],
      );
    }(),
];

/// Due cards first, oldest due first, then up to [newCardsPerSession] new ones in content order.
List<Flashcard> sessionQueue(List<Flashcard> cards, Progress progress, int today) {
  final due = [
    for (final (i, c) in cards.indexed)
      if (progress.cards[c.id] case final s? when s.dueDay <= today) (due: s.dueDay, at: i, card: c),
  ]..sort((a, b) => a.due != b.due ? a.due.compareTo(b.due) : a.at.compareTo(b.at));
  return [
    for (final d in due) d.card,
    ...cards.where((c) => !progress.cards.containsKey(c.id)).take(newCardsPerSession),
  ];
}

/// Counts for one deck. [hard] counts reviews rated again or hard.
typedef DeckStats = ({int total, int seen, int mastered, int reviews, int hard});

/// Summarises saved progress for some cards.
DeckStats statsFor(List<Flashcard> cards, Progress progress) {
  final ids = {for (final c in cards) c.id};
  final states = [for (final id in ids) ?progress.cards[id]];
  final history = progress.history.where((h) => ids.contains(h.cardId)).toList();
  return (
    total: ids.length,
    seen: states.length,
    mastered: states.where((s) => s.intervalDays >= masteredIntervalDays).length,
    reviews: history.length,
    hard: history.where((h) => h.rating == Rating.again || h.rating == Rating.hard).length,
  );
}

/// Consecutive days with at least one review, ending today or yesterday.
int streak(Progress progress, int today) {
  final days = {for (final h in progress.history) h.day};
  var day = days.contains(today) ? today : today - 1;
  var count = 0;
  while (days.contains(day)) {
    count++;
    day--;
  }
  return count;
}

/// Quotes one CSV field. A leading quote mark stops spreadsheets reading text as a formula.
String csvField(String value) {
  final safe = value.startsWith(RegExp(r'[=+\-@\t\r]')) ? "'$value" : value;
  return '"${safe.replaceAll('"', '""')}"';
}

/// All cards as CSV: a comment line with version and date, a header row, one row per card.
String flashcardCsv(ContentBundle bundle, DateTime date) {
  final citations = {for (final c in bundle.citations) c.key: c};
  final facts = {
    for (final e in bundle.entries)
      for (final f in e.facts) f.id: f,
  };
  final rows = [
    '# ImmunoAtlas $appVersion flashcards, exported ${date.toIso8601String().substring(0, 10)}. '
        'Draft content, not checked by a person. Educational only.',
    'front,back,source',
    for (final c in bundle.flashcards)
      [
        c.front,
        c.back,
        {
          for (final key in facts[c.factId]?.citations ?? const <String>[])
            if (citations[key] case final s?) '${s.source}, ${s.locator} (${s.license}) ${s.url}',
        }.join('; '),
      ].map(csvField).join(','),
  ];
  return '${rows.join('\r\n')}\r\n';
}
