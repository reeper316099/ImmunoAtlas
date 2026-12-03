/// Each validator must pass good samples and fail deliberately broken ones.
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/domain/models/bundle.dart';
import 'package:immunoatlas/domain/models/reader.dart';
import 'package:immunoatlas/domain/validation/content_validator.dart';
import 'package:immunoatlas/domain/validation/diagram_validator.dart';
import 'package:immunoatlas/domain/validation/offline_check.dart';

import '../support/sample_content.dart';

/// Applies [breakIt] to a good sample and returns the validator's messages.
String errorsAfter(void Function(Map<String, Object?> content) breakIt) {
  final content = sampleContent();
  breakIt(content);
  return validateContent(ContentBundle.fromJson(content)).join('\n');
}

/// Runs all validator tests.
void main() {
  test('the good sample passes', () => expect(errorsAfter((_) {}), isEmpty));

  final cases = <String, (void Function(Map<String, Object?>), String)>{
    'fact with no citation': (
      (c) => first(first(c, 'entries'), 'facts')['citations'] = <Object?>[],
      'needs at least one citation',
    ),
    'uncited relation': (
      (c) => first(first(c, 'entries'), 'relations')['factIds'] = <Object?>[],
      'relation produces "alpha": needs at least one fact',
    ),
    'derivesFrom loop': (
      (c) => first(first(c, 'entries'), 'relations')['type'] = 'derivesFrom',
      'derivesFrom forms a loop',
    ),
    'unused quiz rule': ((c) => first(c, 'quizRules')['type'] = 'activates', 'no entry has this relation'),
    'zero-length walkthrough step': (
      (c) => first(first(c, 'walkthroughs'), 'steps')['seconds'] = 0,
      'seconds must be positive',
    ),
    'unknown citation key': (
      (c) => first(first(c, 'entries'), 'facts')['citations'] = ['nope'],
      'unknown citation "nope"',
    ),
    'unresolved relation': (
      (c) => first(first(c, 'entries'), 'relations')['target'] = 'ghost',
      'unknown relation target',
    ),
    'uncited prose': (
      (c) => first(c, 'entries')['summary'] = {'text': 't', 'factIds': <Object?>[]},
      'summary: needs at least one fact',
    ),
    'duplicate id': ((c) => c['entries'] = [first(c, 'entries'), first(c, 'entries')], 'duplicate id'),
    'flashcard without entry': ((c) => first(c, 'flashcards')['entryId'] = 'ghost', 'flashcard "card1": unknown entry'),
    'question without fact': ((c) => first(c, 'questions')['factIds'] = <Object?>[], 'needs at least one fact'),
    'answer out of range': ((c) => first(c, 'questions')['answer'] = 5, 'answer is not one of the options'),
    'hotspot to missing entry': (
      (c) => first(first(c, 'diagrams'), 'hotspots')['entryId'] = 'ghost',
      'unknown hotspot entry',
    ),
    'hotspot to missing element': (
      (c) => first(first(c, 'diagrams'), 'hotspots')['elementId'] = 'ghost',
      'unknown hotspot element',
    ),
    'reviewed with no reviewer': ((c) => first(c, 'entries')['status'] = 'reviewed', 'needs reviewedBy'),
    'unknown ontology id': ((c) => first(c, 'entries')['ontologyId'] = 'CL:9999999', 'unknown ontology id'),
    'walkthrough highlight missing': (
      (c) => first(first(c, 'walkthroughs'), 'steps')['highlight'] = ['ghost'],
      'unknown highlighted element',
    ),
  };
  for (final MapEntry(key: name, value: (breakIt, message)) in cases.entries) {
    test('content validator rejects: $name', () => expect(errorsAfter(breakIt), contains(message)));
  }

  test('parser rejects a misspelled field', () {
    final content = sampleContent();
    first(content, 'entries')['sumary'] = 'x';
    expect(() => ContentBundle.fromJson(content), throwsA(isA<ContentFormatException>()));
  });

  group('diagram validator', () {
    /// Validates the sample diagram after an optional change.
    String check(void Function(Map<String, Object?>) change, {String provenance = '## d1\n`alpha.f1`\n'}) {
      final diagram = first(sampleContent(), 'diagrams');
      change(diagram);
      return validateDiagramSource('d1.json', jsonEncode(diagram), provenance).join('\n');
    }

    test('passes a good diagram', () => expect(check((_) {}), isEmpty));
    test('rejects links', () => expect(check((d) => d['title'] = 'see https://x'), contains('contains a link')));
    test('rejects images', () => expect(check((d) => d['title'] = 'photo.png'), contains('embedded image')));
    test('rejects a missing size', () => expect(check((d) => d.remove('size')), contains('size')));
    test('rejects a missing description', () => expect(check((d) => d.remove('description')), contains('description')));
    test(
      'rejects duplicate element ids',
      () => expect(
        check((d) => d['elements'] = [first(d, 'elements'), first(d, 'elements')]),
        contains('duplicate element id'),
      ),
    );
    test(
      'rejects a dangling hotspot',
      () => expect(check((d) => first(d, 'hotspots')['elementId'] = 'x'), contains('missing element')),
    );
    test(
      'rejects provenance that omits a fact',
      () => expect(check((_) {}, provenance: '## d1\n'), contains('alpha.f1')),
    );
    test(
      'rejects shapes outside the drawing',
      () => expect(check((d) => first(d, 'elements')['points'] = [5, 5, 10]), contains('outside the drawing')),
    );
    test('rejects a missing provenance record', () => expect(check((_) {}, provenance: ''), contains('no "## d1"')));
    test(
      'rejects an oversize file',
      () => expect(check((d) => d['title'] = 'a' * maxDiagramBytes), contains('larger than')),
    );
  });

  group('offline check', () {
    test('flags networking packages', () {
      expect(findNetworkPackages(['material_ui', 'http']), hasLength(1));
      expect(findNetworkPackages(['material_ui']), isEmpty);
    });
    test('flags networking code', () {
      expect(findNetworkCode('a.dart', 'final c = HttpClient();'), hasLength(1));
      expect(findNetworkCode('a.dart', "Image.network('x')"), hasLength(1));
      expect(findNetworkCode('a.dart', 'final x = 1;'), isEmpty);
    });
    test('flags network entitlements', () {
      expect(findNetworkEntitlements('r', '<key>com.apple.security.network.client</key>'), hasLength(1));
      expect(findNetworkEntitlements('r', '<key>com.apple.security.app-sandbox</key>'), isEmpty);
    });
  });
}
