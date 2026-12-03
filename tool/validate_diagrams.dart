/// Usage: dart run tool/validate_diagrams.dart [projectRoot]
library;

import 'dart:io';

import 'package:immunoatlas/domain/validation/diagram_validator.dart';

import 'src/content_files.dart';
import 'src/report.dart';

/// Checks every diagram source file.
void main(List<String> args) {
  final root = args.isEmpty ? '.' : args.first;
  final record = File('$root/docs/DIAGRAM-PROVENANCE.md');
  final provenance = record.existsSync() ? record.readAsStringSync() : '';
  final files = jsonFiles(Directory('$root/content/diagrams'));
  report('validate_diagrams', [
    for (final f in files) ...validateDiagramSource(f.uri.pathSegments.last, f.readAsStringSync(), provenance),
  ], '${files.length} diagrams');
}
