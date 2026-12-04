# Algorithms

Code: `lib/domain/`. Tests: `test/unit/`.

## Spaced repetition: SM-2
Source: P. A. Wozniak, https://super-memory.com/english/ol/sm2.htm (read 2026-12-02).

State per card: easiness factor `EF` (starts 2.5), repetition count `n` (starts 0), interval `I` in days.

For a review with quality `q` (0-5):
- If `q >= 3`:
  - `EF' = EF + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02))`, with a floor of 1.3
  - `n' = n + 1`
  - `I = 1` if `n' = 1`; `I = 6` if `n' = 2`; otherwise `I = ceil(previous I * EF')`
- If `q < 3`: `n' = 0`, next interval is 1 day, `EF` unchanged.
- If `q < 4`: show the card again in the same session. These extra showings do not change `EF`, `n` or `I`.

Buttons: again = 1, hard = 3, good = 4, easy = 5. EF changes: hard -0.14, good 0, easy +0.10.

Choices of ours, or places the source is ambiguous:
- The source uses a 0-5 scale. The four-button mapping is our choice.
- The source does not clearly say whether the interval uses the old or new EF. We use the new one.
- Its step order suggests updating EF after every response, but its failure rule says not to change EF. We do not change it.
- Dates are local calendar days. A late review gets no bonus.
- EF is stored in hundredths and intervals use whole-number arithmetic, so rounding up is exact.
- Intervals are capped at 36,500 days.

Property to test: after a successful review the interval never shrinks.

## Search ranking
BM25 (formula as given at https://en.wikipedia.org/wiki/Okapi_BM25; defaults k1 = 1.2, b = 0.75 match Apache Lucene's BM25Similarity).

`IDF(t) = ln((N - n(t) + 0.5) / (n(t) + 0.5) + 1)`

Fields are combined in the simple BM25F style: each field's term count is length-normalised, multiplied by a boost,
summed, and then saturated once:

`tf(t) = sum over fields of boost_f * count_f(t) / (1 - b + b * len_f / avglen_f)`
`score = sum over query terms of IDF(t) * tf(t) * (k1 + 1) / (tf(t) + k1)`

Boosts (our choice, to be tuned by tests): title 3.0, aliases 2.5, oneLine 1.5, body 1.0.

Result order:
1. Normalised query equals a title.
2. Normalised query equals an alias.
3. Everything else by score.
Ties: title A-Z, then id.

Normalisation: lower-case, strip diacritics, split on punctuation. A hyphenated word is indexed both split and joined
("T-cell" gives `t`, `cell`, `tcell`). Optional typo tolerance: edit distance 1, only for terms of 5+ letters.

Also:
- Greek letters are spelled out; `+` is kept (`CD4+`).
- A single letter followed by a word is also joined (`T cell` gives `tcell`).
- The last query word, from 3 letters, also matches as a prefix (for search-as-you-type).
- Typo tolerance applies only when nothing else matched that word.
- Prefix and typo matches count half. Each query word counts once, using its best match.
- Titles must be unique ignoring spacing and punctuation (the content validator enforces this).

## Quiz generation
- Source: cited relations only. Stem: a fixed template per relation type. Explanation: the supporting facts, verbatim.
- A question is generated only for a (relation, target) pair listed in `content/quiz_rules.json`. Listing it is a
  person's statement that, among this app's entries, everything with that relation records it. Without this, a
  "wrong" option could be true but simply not written down.
- `derivesFrom`, `partOf` and `locatedIn` chain, so anything that reaches the target by a chain counts as correct.
- Wrong options: same entry type as the answer, not correct, not the target. Prefer shared tags and relation
  targets; ties are random. Three wanted, at least two, else no question.
- A seed makes the output repeatable on the same Dart version.
- Limit: the code cannot judge meaning (for example overlapping categories). Generated questions still need review.

## Walkthrough timeline
A pure state (step, time into step, playing). The UI supplies elapsed time. Advancing may cross several steps and
stops at the end; play after the end restarts. Reduced motion disables playback and counts progress by steps.

## Lineage layout
Rows are depth. Leaves take consecutive columns; a parent is midway between its first and last child, so subtrees
never share columns. Roots and siblings are ordered by id. The first listed parent forms the tree; further parents
are returned separately to be drawn as extra links. Loops are rejected.

## Decks, queues and progress
These rules are our own choices (`lib/domain/study/study.dart`).
- One deck per topic. A card or question belongs if the topic cites its fact or links its entry.
- Session queue: due cards first (oldest due date first), then up to 20 never-seen cards in content order.
- Mastered: next review is 6 or more days away.
- Weak areas count reviews rated again or hard.
- Streak: consecutive days with at least one review, ending today or yesterday.
- Quiz results are not saved.
- CSV export quotes every field and prefixes `'` to text that a spreadsheet could read as a formula.
