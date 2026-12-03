/// Usage: dart run tool/validate_content.dart [projectRoot]
library;

import 'package:immunoatlas/domain/models/reader.dart';
import 'package:immunoatlas/domain/validation/content_validator.dart';

import 'src/content_files.dart';
import 'src/report.dart';

/// Validates authored content and reports every broken rule.
void main(List<String> args) {
  try {
    final b = parseContent(args.isEmpty ? '.' : args.first);
    report(
      'validate_content',
      validateContent(b),
      '${b.entries.length} entries, ${b.citations.length} citations, ${b.diagrams.length} diagrams, '
          '${b.flashcards.length} flashcards, ${b.questions.length} questions, ${b.ontologyIds.length} ontology terms',
    );
  } on ContentFormatException catch (e) {
    report('validate_content', [e.message], '');
  }
}
