/// Runs the command-line validators on a good project and on broken copies, checking exit codes.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Runs one tool against a project folder.
Future<ProcessResult> run(String tool, String root) =>
    Process.run('dart', ['run', 'tool/$tool.dart', root], runInShell: Platform.isWindows);

/// Runs all tool tests.
void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('immunoatlas_tools');
    File('${root.path}/content/sources.yaml')
      ..createSync(recursive: true)
      ..writeAsStringSync('citations:\n  c1: {source: s, locator: l, accessed: "2026-12-02", license: x, url: u}\n');
  });
  tearDown(() => root.deleteSync(recursive: true));

  /// Writes one content file into the temporary project.
  void write(String path, Object? json) => File('${root.path}/content/$path')
    ..createSync(recursive: true)
    ..writeAsStringSync(jsonEncode(json));

  test('the real project passes both validators', () async {
    for (final tool in ['validate_content', 'validate_diagrams']) {
      final result = await run(tool, '.');
      expect(result.exitCode, 0, reason: '${result.stderr}');
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('broken content fails and build writes nothing', () async {
    write('cells/bad.json', {'id': 'bad'});
    expect((await run('validate_content', root.path)).exitCode, 1);
    expect((await run('build_content', root.path)).exitCode, 1);
    expect(File('${root.path}/assets/data/content.json').existsSync(), isFalse);
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('broken diagram fails', () async {
    write('diagrams/bad.json', {'id': 'bad', 'title': 'https://example.com'});
    final result = await run('validate_diagrams', root.path);
    expect(result.exitCode, 1);
    expect('${result.stderr}', contains('contains a link'));
  }, timeout: const Timeout(Duration(minutes: 3)));
}
