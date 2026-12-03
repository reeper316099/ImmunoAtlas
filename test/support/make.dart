/// Builders for made-up entries used by the logic tests. No real science.
library;

import 'package:immunoatlas/domain/models/bundle.dart';
import 'package:immunoatlas/domain/models/entry.dart';
import 'package:immunoatlas/domain/models/study.dart';

/// Makes one entry with a single fact.
Entry entry(
  String id, {
  String? title,
  List<String> aliases = const [],
  String oneLine = 'filler words',
  String body = 'filler words',
  EntryType type = EntryType.cell,
  List<(RelationType, String)> relations = const [],
  List<String> tags = const [],
}) {
  final cited = Prose(text: oneLine, factIds: ['$id.f1']);
  return Entry(
    id: id,
    type: type,
    title: title ?? id,
    aliases: aliases,
    oneLine: cited,
    summary: Prose(text: body, factIds: ['$id.f1']),
    sections: const [],
    facts: [
      Fact(id: '$id.f1', statement: 'Statement about $id.', citations: const ['c'], simplified: false),
    ],
    relations: [
      for (final (t, target) in relations) Relation(type: t, target: target, factIds: ['$id.f1']),
    ],
    diagrams: const [],
    tags: tags,
    cdMarkers: const [],
    status: EntryStatus.draft,
  );
}

/// Wraps entries and quiz rules in a bundle.
ContentBundle bundleOf(List<Entry> entries, [List<QuizRule> rules = const []]) => ContentBundle(
  citations: const [],
  entries: entries,
  diagrams: const [],
  topics: const [],
  flashcards: const [],
  questions: const [],
  walkthroughs: const [],
  ontology: const [],
  quizRules: rules,
);
