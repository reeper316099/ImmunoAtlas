/// Encyclopedia entries, their facts and relations, and the citations behind them.
library;

import 'reader.dart';

enum EntryType { cell, organ, molecule, process, concept, disorderConcept }

enum EntryStatus { draft, reviewed }

enum RelationType { derivesFrom, produces, recognizes, presentsTo, activates, locatedIn, partOf }

/// Where a claim can be checked.
class Citation {
  const Citation({
    required this.key,
    required this.source,
    required this.locator,
    required this.accessed,
    required this.license,
    required this.url,
  });

  final String key, source, locator, accessed, license, url;

  /// Parses one citation.
  factory Citation.read(Reader r) => Citation(
    key: r.string('key'),
    source: r.string('source'),
    locator: r.string('locator'),
    accessed: r.string('accessed'),
    license: r.string('license'),
    url: r.string('url'),
  );
}

/// Text in our own words that is backed by one or more facts.
class Prose {
  const Prose({required this.text, required this.factIds});

  final String text;
  final List<String> factIds;

  /// Parses a text block and the ids of the facts that support it.
  factory Prose.read(Reader r) => Prose(text: r.string('text'), factIds: r.strings('factIds'));
}

/// A headed part of an entry page.
class Section {
  const Section({required this.heading, required this.body});

  final String heading;
  final Prose body;

  /// Parses one section.
  factory Section.read(Reader r) => Section(
    heading: r.string('heading'),
    body: Prose(text: r.string('text'), factIds: r.strings('factIds')),
  );
}

/// One checkable statement.
class Fact {
  const Fact({
    required this.id,
    required this.statement,
    required this.citations,
    required this.simplified,
    this.note,
    this.differs,
  });

  final String id, statement;
  final List<String> citations;
  final bool simplified;
  final String? note;

  /// Set when references disagree; shown beside the fact.
  final String? differs;

  /// Parses one fact.
  factory Fact.read(Reader r) => Fact(
    id: r.string('id'),
    statement: r.string('statement'),
    citations: r.strings('citations'),
    simplified: r.boolean('simplified'),
    note: r.optionalString('note'),
    differs: r.optionalString('differs'),
  );
}

/// A typed link from one entry to another. It is a factual claim, so it names the facts that support it.
class Relation {
  const Relation({required this.type, required this.target, required this.factIds});

  final RelationType type;
  final String target;
  final List<String> factIds;

  /// Parses one relation.
  factory Relation.read(Reader r) =>
      Relation(type: r.oneOf('type', RelationType.values), target: r.string('target'), factIds: r.strings('factIds'));
}

/// One encyclopedia entry.
class Entry {
  const Entry({
    required this.id,
    required this.type,
    required this.title,
    required this.aliases,
    required this.oneLine,
    required this.summary,
    required this.sections,
    required this.facts,
    required this.relations,
    required this.diagrams,
    required this.tags,
    required this.cdMarkers,
    required this.status,
    this.ontologyId,
    this.lastReviewed,
    this.reviewedBy,
  });

  final String id, title;
  final EntryType type;
  final List<String> aliases, diagrams, tags, cdMarkers;
  final Prose oneLine, summary;
  final List<Section> sections;
  final List<Fact> facts;
  final List<Relation> relations;
  final EntryStatus status;
  final String? ontologyId, lastReviewed, reviewedBy;

  /// Parses one entry file.
  factory Entry.read(Reader r) => Entry(
    id: r.string('id'),
    type: r.oneOf('type', EntryType.values),
    title: r.string('title'),
    aliases: r.strings('aliases'),
    oneLine: Reader.object(r.raw('oneLine'), '${r.where}.oneLine', Prose.read),
    summary: Reader.object(r.raw('summary'), '${r.where}.summary', Prose.read),
    sections: r.objects('sections', Section.read),
    facts: r.objects('facts', Fact.read),
    relations: r.objects('relations', Relation.read),
    diagrams: r.strings('diagrams'),
    tags: r.strings('tags'),
    cdMarkers: r.strings('cdMarkers'),
    status: r.oneOf('status', EntryStatus.values),
    ontologyId: r.optionalString('ontologyId'),
    lastReviewed: r.optionalString('lastReviewed'),
    reviewedBy: r.optionalString('reviewedBy'),
  );
}
