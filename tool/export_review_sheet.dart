/// Usage: dart run tool/export_review_sheet.dart  (writes build/review_sheet.md for spot-checking facts)
library;

import 'dart:io';

import 'src/content_files.dart';

/// Lists every fact with its citations.
void main(List<String> args) {
  final bundle = parseContent(args.isEmpty ? '.' : args.first);
  final citations = {for (final c in bundle.citations) c.key: c};
  final out = StringBuffer('# Review sheet\n');
  for (final e in [...bundle.entries]..sort((a, b) => a.id.compareTo(b.id))) {
    out.writeln('\n## ${e.title} (${e.status.name})');
    for (final f in e.facts) {
      final where = [for (final k in f.citations) citations[k]?.locator ?? k].join('; ');
      out.writeln('- `${f.id}` ${f.statement} — $where');
    }
  }
  File('build/review_sheet.md')
    ..createSync(recursive: true)
    ..writeAsStringSync(out.toString());
  stdout.writeln('wrote build/review_sheet.md (${bundle.entries.expand((e) => e.facts).length} facts)');
}
