/// Alphabetical list of every title and alias.
library;

import 'models/entry.dart';
import 'search/tokenizer.dart';

/// A glossary line; [isAlias] terms point at their entry's title.
typedef GlossaryTerm = ({String term, Entry entry, bool isAlias});

/// Builds the glossary, sorted ignoring case and accents.
List<GlossaryTerm> buildGlossary(Iterable<Entry> entries) => [
  for (final e in entries) ...[
    (term: e.title, entry: e, isAlias: false),
    for (final a in e.aliases) (term: a, entry: e, isAlias: true),
  ],
]..sort((a, b) => fold(a.term).compareTo(fold(b.term)));
