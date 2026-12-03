/// Safety and completeness rules for one diagram source file.
library;

import 'dart:convert';

import '../models/diagram.dart';
import '../models/reader.dart';

/// Size budget for one diagram source file.
const int maxDiagramBytes = 200 * 1024;

final RegExp _external = RegExp(
  r'(https?:|data:|file:|href|<script|<image|\.(png|jpe?g|gif|webp)\b)',
  caseSensitive: false,
);

/// Returns one message per broken rule. [provenance] is the text of DIAGRAM-PROVENANCE.md.
List<String> validateDiagramSource(String fileName, String source, String provenance) {
  final errors = <String>[];
  if (utf8.encode(source).length > maxDiagramBytes) errors.add('$fileName: larger than $maxDiagramBytes bytes');
  if (_external.hasMatch(source)) errors.add('$fileName: contains a link, embedded image or script');
  final Diagram d;
  try {
    d = Reader.object(jsonDecode(source), fileName, Diagram.read);
  } on ContentFormatException catch (e) {
    return errors..add(e.message);
  } on FormatException catch (e) {
    return errors..add('$fileName: not valid JSON (${e.message})');
  }
  if (d.width <= 0 || d.height <= 0) errors.add('$fileName: size must be positive');
  if (d.legend.isEmpty) errors.add('$fileName: needs a legend');
  if (d.hotspots.isEmpty) errors.add('$fileName: needs at least one hotspot');
  final seen = <String>{};
  for (final e in d.elements) {
    if (!seen.add(e.id)) errors.add('$fileName: duplicate element id "${e.id}"');
    if (!d.layers.contains(e.layer)) errors.add('$fileName: element "${e.id}" uses unknown layer "${e.layer}"');
    if (e.step < 0 || e.step > d.steps.length) errors.add('$fileName: element "${e.id}" uses unknown step ${e.step}');
  }
  for (final h in d.hotspots) {
    if (!seen.contains(h.elementId)) errors.add('$fileName: hotspot points at missing element "${h.elementId}"');
  }
  for (final e in d.elements) {
    final (left, top, width, height) = boundsOf(e);
    if (left < 0 || top < 0 || left + width > d.width || top + height > d.height) {
      errors.add('$fileName: element "${e.id}" falls outside the drawing');
    }
  }
  final record = RegExp('^## ${RegExp.escape(d.id)}\\s*\$', multiLine: true).firstMatch(provenance);
  if (record == null) {
    errors.add('$fileName: no "## ${d.id}" record in docs/DIAGRAM-PROVENANCE.md');
  } else {
    final section = provenance.substring(record.end).split(RegExp('^## ', multiLine: true)).first;
    for (final fact in d.descriptionFactIds) {
      if (!section.contains('`$fact`')) errors.add('$fileName: provenance does not list fact "$fact"');
    }
  }
  return errors;
}
