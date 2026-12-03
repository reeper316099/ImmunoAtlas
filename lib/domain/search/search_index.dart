/// Ranked search over entries. See ALGORITHMS.md for the formula and its sources.
library;

import 'dart:math';

import '../models/entry.dart';
import 'tokenizer.dart';

/// Searchable parts of an entry, with their weight in the score.
enum SearchField {
  title(3.0),
  aliases(2.5),
  oneLine(1.5),
  body(1.0);

  const SearchField(this.boost);

  final double boost;
}

/// How a result earned its place; lower index ranks first.
enum MatchTier { exactTitle, exactAlias, ranked }

/// One result, with enough detail to explain why it matched.
class SearchHit {
  const SearchHit({required this.entry, required this.tier, required this.score, required this.matches});

  final Entry entry;
  final MatchTier tier;
  final double score;

  /// Matched index term and the fields it was found in.
  final Map<String, Set<SearchField>> matches;
}

/// Term counts and lengths for one entry.
class _Document {
  _Document(this.entry) {
    final texts = <SearchField, List<String>>{
      SearchField.title: [entry.title],
      SearchField.aliases: entry.aliases,
      SearchField.oneLine: [entry.oneLine.text],
      SearchField.body: [
        entry.summary.text,
        for (final s in entry.sections) ...[s.heading, s.body.text],
        for (final f in entry.facts) f.statement,
      ],
    };
    for (final MapEntry(key: field, value: parts) in texts.entries) {
      var length = 0;
      for (final part in parts) {
        final base = words(part);
        length += base.length;
        // Joined forms are findable but do not make the field count as longer.
        for (final term in [...base, ...joinedForms(part)]) {
          final byField = counts.putIfAbsent(term, () => {});
          byField[field] = (byField[field] ?? 0) + 1;
        }
      }
      lengths[field] = length;
    }
  }

  final Entry entry;
  final Map<String, Map<SearchField, int>> counts = {};
  final Map<SearchField, int> lengths = {};
}

/// An in-memory index built once from the content.
class SearchIndex {
  SearchIndex(Iterable<Entry> entries) : _documents = [for (final e in entries) _Document(e)] {
    for (final doc in _documents) {
      for (final term in doc.counts.keys) {
        _documentFrequency[term] = (_documentFrequency[term] ?? 0) + 1;
      }
    }
    for (final field in SearchField.values) {
      final total = _documents.fold(0, (sum, d) => sum + (d.lengths[field] ?? 0));
      _averageLength[field] = _documents.isEmpty ? 0 : total / _documents.length;
    }
  }

  /// Standard BM25 constants.
  static const double k1 = 1.2;
  static const double b = 0.75;

  /// Weight of a prefix or one-typo match compared with an exact term.
  static const double approximateWeight = 0.5;

  final List<_Document> _documents;
  final Map<String, int> _documentFrequency = {};
  final Map<SearchField, double> _averageLength = {};

  /// Inverse document frequency: rare terms count for more.
  double _idf(String term) {
    final n = _documentFrequency[term] ?? 0;
    return log((_documents.length - n + 0.5) / (n + 0.5) + 1);
  }

  /// BM25F score of one term in one document: weight the fields first, then saturate once.
  double _termScore(_Document doc, String term) {
    final byField = doc.counts[term];
    if (byField == null) return 0;
    var tf = 0.0;
    for (final field in SearchField.values) {
      final count = byField[field];
      if (count == null) continue;
      final average = _averageLength[field] ?? 0;
      final relative = average == 0 ? 1.0 : (doc.lengths[field] ?? 0) / average;
      tf += field.boost * count / (1 - b + b * relative);
    }
    return _idf(term) * tf * (k1 + 1) / (tf + k1);
  }

  /// Index terms a query term may stand for, with a weight. Exact terms win; otherwise prefix or one typo.
  Map<String, double> _expand(String term, {required bool isLast}) {
    final out = <String, double>{if (_documentFrequency.containsKey(term)) term: 1.0};
    final vocabulary = _documentFrequency.keys.toList()..sort();
    // The last word may still be half typed.
    if (isLast && term.length >= 3) {
      for (final v in vocabulary) {
        if (v != term && v.startsWith(term)) out[v] = approximateWeight;
      }
    }
    if (out.isEmpty && term.length >= 5) {
      for (final v in vocabulary) {
        if (withinOneEdit(term, v)) out[v] = approximateWeight;
      }
    }
    return out;
  }

  /// Returns matching entries, best first. The order never depends on the order entries were given in.
  List<SearchHit> search(String query) {
    final key = compactKey(query);
    if (key.isEmpty) return const [];
    final base = words(query);
    final terms = [
      for (final (i, t) in base.indexed) _expand(t, isLast: i == base.length - 1),
      for (final t in joinedForms(query)) _expand(t, isLast: false),
    ];
    final hits = <SearchHit>[];
    for (final doc in _documents) {
      final entry = doc.entry;
      final tier = compactKey(entry.title) == key
          ? MatchTier.exactTitle
          : entry.aliases.any((a) => compactKey(a) == key)
          ? MatchTier.exactAlias
          : MatchTier.ranked;
      var score = 0.0;
      final matches = <String, Set<SearchField>>{};
      for (final candidates in terms) {
        // Each query term counts once: its best expansion in this document.
        var best = 0.0;
        for (final MapEntry(key: term, value: weight) in candidates.entries) {
          final value = weight * _termScore(doc, term);
          if (value <= 0) continue;
          best = max(best, value);
          matches[term] = {...?doc.counts[term]?.keys};
        }
        score += best;
      }
      if (tier != MatchTier.ranked || score > 0) {
        hits.add(SearchHit(entry: entry, tier: tier, score: score, matches: matches));
      }
    }
    return hits..sort(_compare);
  }

  /// Tier, then score, then title, then id.
  static int _compare(SearchHit a, SearchHit b) {
    var order = a.tier.index.compareTo(b.tier.index);
    if (order == 0) order = b.score.compareTo(a.score);
    if (order == 0) order = fold(a.entry.title).compareTo(fold(b.entry.title));
    return order != 0 ? order : a.entry.id.compareTo(b.entry.id);
  }
}

/// True if one insertion, deletion, substitution or swap of neighbours turns [a] into [b].
bool withinOneEdit(String a, String b) {
  if (a == b) return true;
  if ((a.length - b.length).abs() > 1) return false;
  var i = 0;
  while (i < a.length && i < b.length && a[i] == b[i]) {
    i++;
  }
  if (a.length > b.length) return a.substring(i + 1) == b.substring(i);
  if (b.length > a.length) return b.substring(i + 1) == a.substring(i);
  if (a.substring(i + 1) == b.substring(i + 1)) return true;
  return i + 1 < a.length && a[i] == b[i + 1] && a[i + 1] == b[i] && a.substring(i + 2) == b.substring(i + 2);
}
