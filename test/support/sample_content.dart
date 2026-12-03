/// A tiny made-up content set. Tests copy it and break one thing at a time.
library;

import 'dart:convert';

/// Returns a fresh, valid content map with no real science in it.
Map<String, Object?> sampleContent() {
  final Object? decoded = jsonDecode('''
{
 "citations": [{"key":"c1","source":"s","locator":"l","accessed":"2026-12-02","license":"x","url":"u"}],
 "entries": [{
   "id":"alpha","type":"cell","title":"Alpha","aliases":["a"],
   "oneLine":{"text":"t","factIds":["alpha.f1"]},
   "summary":{"text":"t","factIds":["alpha.f1"]},
   "sections":[{"heading":"h","text":"t","factIds":["alpha.f1"]}],
   "facts":[{"id":"alpha.f1","statement":"s","citations":["c1"],"simplified":false}],
   "relations":[{"type":"produces","target":"alpha","factIds":["alpha.f1"]}],
   "diagrams":["d1"],"tags":[],"status":"draft"
 }],
 "diagrams": [{
   "id":"d1","title":"t","description":"d","descriptionFactIds":["alpha.f1"],"simplified":"n",
   "size":[100,100],"legend":["l"],"layers":["art"],"steps":[],
   "elements":[{"id":"e1","kind":"circle","layer":"art","step":0,"points":[50,50,10],"fill":"primary"}],
   "hotspots":[{"elementId":"e1","entryId":"alpha","label":"Alpha"}]
 }],
 "topics": [{"id":"t1","title":"t","order":1,"blocks":[{"kind":"facts","ids":["alpha.f1"]}]}],
 "flashcards": [{"id":"card1","entryId":"alpha","factId":"alpha.f1","front":"f","back":"b","source":"authored"}],
 "questions": [{"id":"q1","type":"mcq","stem":"s","options":["a","b"],"answer":0,
   "entryIds":["alpha"],"factIds":["alpha.f1"],"explanation":"e","source":"authored"}],
 "walkthroughs": [{"id":"w1","title":"t","steps":[{"text":"t","simplified":"n","factIds":["alpha.f1"],"diagramId":"d1","highlight":["e1"],"seconds":5}]}],
 "ontology": [],
 "quizRules": [{"type":"produces","target":"alpha"}]
}
''');
  if (decoded is Map<String, Object?>) return decoded;
  throw StateError('sample content must be an object');
}

/// Returns the first object in one of the sample lists.
Map<String, Object?> first(Map<String, Object?> content, String key) {
  if (content[key] case [final Map<String, Object?> item, ...]) return item;
  throw StateError('no item in $key');
}
