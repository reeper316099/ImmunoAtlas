/// Cross-reference rules that a single file cannot check on its own.
library;

import '../graph/relations.dart';
import '../models/bundle.dart';
import '../models/entry.dart';
import '../models/study.dart';
import '../models/topic.dart';
import '../search/tokenizer.dart';

final RegExp _slug = RegExp(r'^[a-z0-9]+([-.][a-z0-9]+)*$');
final RegExp _date = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Returns one message per broken rule; an empty list means the content is valid.
List<String> validateContent(ContentBundle bundle) {
  final errors = <String>[];

  /// Records badly formed and repeated ids within one kind, and returns the set of ids.
  Set<String> ids(String kind, Iterable<String> all) {
    final seen = <String>{};
    for (final id in all) {
      if (!_slug.hasMatch(id)) errors.add('$kind "$id": id must be a lower-case slug');
      if (!seen.add(id)) errors.add('$kind "$id": duplicate id');
    }
    return seen;
  }

  final citations = ids('citation', bundle.citations.map((c) => c.key));
  final entries = ids('entry', bundle.entries.map((e) => e.id));
  final facts = ids('fact', bundle.entries.expand((e) => e.facts).map((f) => f.id));
  final diagrams = ids('diagram', bundle.diagrams.map((d) => d.id));
  ids('flashcard', bundle.flashcards.map((f) => f.id));
  ids('question', bundle.questions.map((q) => q.id));
  ids('walkthrough', bundle.walkthroughs.map((w) => w.id));

  /// Records each reference that does not resolve.
  void refs(String where, String kind, Iterable<String> wanted, Set<String> known) {
    for (final id in wanted) {
      if (!known.contains(id)) errors.add('$where: unknown $kind "$id"');
    }
  }

  /// Requires at least one reference, then checks they all resolve.
  void required(String where, String kind, List<String> wanted, Set<String> known) {
    if (wanted.isEmpty) errors.add('$where: needs at least one $kind');
    refs(where, kind, wanted, known);
  }

  for (final e in bundle.entries) {
    final at = 'entry "${e.id}"';
    required('$at oneLine', 'fact', e.oneLine.factIds, facts);
    required('$at summary', 'fact', e.summary.factIds, facts);
    for (final s in e.sections) {
      required('$at section "${s.heading}"', 'fact', s.body.factIds, facts);
    }
    if (e.facts.isEmpty) errors.add('$at: has no facts');
    for (final f in e.facts) {
      required('fact "${f.id}"', 'citation', f.citations, citations);
      if (f.simplified && f.note == null) errors.add('fact "${f.id}": simplified facts need a note');
    }
    refs(at, 'relation target', e.relations.map((r) => r.target), entries);
    for (final r in e.relations) {
      required('$at relation ${r.type.name} "${r.target}"', 'fact', r.factIds, facts);
    }
    refs(at, 'diagram', e.diagrams, diagrams);
    if (e.ontologyId case final id?) refs(at, 'ontology id', [id], bundle.ontology.map((t) => t.id).toSet());
    if (e.status == EntryStatus.reviewed && (e.reviewedBy == null || !_date.hasMatch(e.lastReviewed ?? ''))) {
      errors.add('$at: "reviewed" needs reviewedBy and lastReviewed (YYYY-MM-DD)');
    }
  }

  // An exact title search must have one answer.
  final titles = <String>{};
  for (final e in bundle.entries) {
    if (!titles.add(compactKey(e.title))) errors.add('entry "${e.id}": title "${e.title}" is already used');
  }

  final derivesFrom = {
    for (final e in bundle.entries)
      e.id: [
        for (final r in e.relations)
          if (r.type == RelationType.derivesFrom) r.target,
      ],
  };
  for (final e in bundle.entries) {
    if (ancestors(e.id, derivesFrom).contains(e.id)) errors.add('entry "${e.id}": derivesFrom forms a loop');
  }

  for (final rule in bundle.quizRules) {
    final used = bundle.entries.any((e) => e.relations.any((r) => r.type == rule.type && r.target == rule.target));
    if (!used) errors.add('quiz rule ${rule.type.name} "${rule.target}": no entry has this relation');
  }

  for (final d in bundle.diagrams) {
    final at = 'diagram "${d.id}"';
    required('$at description', 'fact', d.descriptionFactIds, facts);
    refs(at, 'hotspot entry', d.hotspots.map((h) => h.entryId), entries);
    refs(at, 'hotspot element', d.hotspots.map((h) => h.elementId), d.elements.map((x) => x.id).toSet());
  }

  ids('topic', bundle.topics.map((t) => t.id));
  for (final topic in bundle.topics) {
    final at = 'topic "${topic.id}"';
    if (topic.blocks.isEmpty) errors.add('$at: has no blocks');
    for (final b in topic.blocks) {
      switch (b.kind) {
        case BlockKind.heading:
          break;
        case BlockKind.facts:
          required(at, 'fact', b.ids, facts);
        case BlockKind.diagram:
          required(at, 'diagram', b.ids, diagrams);
        case BlockKind.entries:
          required(at, 'entry', b.ids, entries);
      }
    }
  }

  final factsByEntry = {for (final e in bundle.entries) e.id: e.facts.map((f) => f.id).toSet()};
  for (final c in bundle.flashcards) {
    final at = 'flashcard "${c.id}"';
    refs(at, 'entry', [c.entryId], entries);
    if (c.factId case final id?) refs(at, 'fact of entry "${c.entryId}"', [id], factsByEntry[c.entryId] ?? {});
  }

  for (final q in bundle.questions) {
    final at = 'question "${q.id}"';
    required(at, 'entry', q.entryIds, entries);
    required(at, 'fact', q.factIds, facts);
    switch (q.body) {
      case MultipleChoice(:final options, :final answer):
        if (options.length < 2 || options.toSet().length != options.length) {
          errors.add('$at: needs at least two different options');
        }
        if (answer < 0 || answer >= options.length) errors.add('$at: answer is not one of the options');
      case LabelDiagram(:final diagramId):
        refs(at, 'diagram', [diagramId], diagrams);
      case Match(:final pairs):
        if (pairs.length < 2 || pairs.map((p) => p.$2).toSet().length != pairs.length) {
          errors.add('$at: needs at least two pairs with different right sides');
        }
      case TrueFalse():
        break;
    }
  }

  for (final w in bundle.walkthroughs) {
    if (w.steps.isEmpty) errors.add('walkthrough "${w.id}": has no steps');
    for (final (i, s) in w.steps.indexed) {
      final at = 'walkthrough "${w.id}" step ${i + 1}';
      required(at, 'fact', s.factIds, facts);
      refs(at, 'diagram', [s.diagramId], diagrams);
      final elements = {
        for (final d in bundle.diagrams)
          if (d.id == s.diagramId) ...d.elements.map((x) => x.id),
      };
      refs(at, 'highlighted element', s.highlight, elements);
      if (s.seconds <= 0) errors.add('$at: seconds must be positive');
    }
  }
  return errors;
}
