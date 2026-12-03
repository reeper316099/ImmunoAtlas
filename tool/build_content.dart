/// Usage: dart run tool/build_content.dart [projectRoot]
library;

import 'dart:convert';
import 'dart:io';

import 'package:immunoatlas/domain/models/bundle.dart';
import 'package:immunoatlas/domain/models/reader.dart';
import 'package:immunoatlas/domain/validation/content_validator.dart';

import 'src/content_files.dart';
import 'src/report.dart';

/// Merges authored content into assets/data/content.json, writing nothing if any rule fails.
void main(List<String> args) {
  final root = args.isEmpty ? '.' : args.first;
  try {
    final json = readContent(root);
    final errors = validateContent(ContentBundle.fromJson(json));
    if (errors.isEmpty) {
      File('$root/assets/data/content.json')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('${const JsonEncoder.withIndent(' ').convert(json)}\n');
    }
    report('build_content', errors, 'wrote assets/data/content.json');
  } on ContentFormatException catch (e) {
    report('build_content', [e.message], '');
  }
}
