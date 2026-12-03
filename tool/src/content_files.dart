/// Reads the authored files under content/ into one JSON-shaped map.
library;

import 'dart:convert';
import 'dart:io';

import 'package:immunoatlas/domain/models/bundle.dart';
import 'package:immunoatlas/domain/models/reader.dart';
import 'package:yaml/yaml.dart';

/// Lists .json files in a folder in a stable order.
List<File> jsonFiles(Directory dir) {
  if (!dir.existsSync()) return const [];
  return dir.listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList()
    ..sort((a, b) => a.path.compareTo(b.path));
}

/// Decodes one file, naming it if the JSON is broken.
Object? decodeFile(File file) {
  try {
    return jsonDecode(file.readAsStringSync());
  } on FormatException catch (e) {
    throw ContentFormatException('${file.path}: not valid JSON (${e.message})');
  }
}

/// Turns sources.yaml into a list of citation objects, sorted by key.
List<Map<String, Object?>> readCitations(File file) {
  final Object? doc = loadYaml(file.readAsStringSync());
  final Object? citations = doc is YamlMap ? doc['citations'] : null;
  if (citations is! YamlMap) throw ContentFormatException('${file.path}: expected a "citations" map');
  final keys = citations.keys.map((k) => '$k').toList()..sort();
  return [
    for (final key in keys)
      {
        'key': key,
        if (citations[key] case final YamlMap fields)
          for (final f in fields.entries) '${f.key}': f.value as Object?,
      },
  ];
}

/// Collects all authored content plus the ontology terms from the pipeline output.
Map<String, Object?> readContent(String root) {
  List<Object?> all(List<String> folders) => [
    for (final folder in folders)
      for (final f in jsonFiles(Directory('$root/content/$folder'))) decodeFile(f),
  ];
  final rules = File('$root/content/quiz_rules.json');
  final base = File('$root/assets/data/cells_base.json');
  final Object? decoded = base.existsSync() ? decodeFile(base) : null;
  final ontology = <Object?>[
    if (decoded case {'terms': final List<Object?> terms})
      for (final t in terms)
        if (t case {'id': final String id, 'label': final String label})
          {'id': id, 'label': label, if (t case {'definition': final String d}) 'definition': d},
  ];
  return {
    'citations': readCitations(File('$root/content/sources.yaml')),
    'entries': all(['cells', 'organs', 'molecules', 'processes', 'concepts']),
    'diagrams': all(['diagrams']),
    'topics': all(['topics']),
    'flashcards': _flatten(all(['flashcards'])),
    'questions': _flatten(all(['questions'])),
    'walkthroughs': all(['walkthroughs']),
    'ontology': ontology,
    'quizRules': _flatten([if (rules.existsSync()) decodeFile(rules)]),
  };
}

/// Flashcard and question files each hold a list.
List<Object?> _flatten(List<Object?> files) => [
  for (final f in files)
    if (f is List<Object?>) ...f else f,
];

/// Parses the content under [root].
ContentBundle parseContent(String root) => ContentBundle.fromJson(readContent(root));
