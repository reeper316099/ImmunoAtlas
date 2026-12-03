/// Usage: dart run tool/check_offline.dart  (from the project root)
library;

import 'dart:convert';
import 'dart:io';

import 'package:immunoatlas/domain/validation/offline_check.dart';

import 'src/report.dart';

/// Returns the names of all packages the app needs at run time, following only non-dev dependencies.
Set<String> runtimePackages(Object? deps) {
  if (deps case {'root': final String root, 'packages': final List<Object?> packages}) {
    final graph = <String, List<String>>{};
    for (final p in packages) {
      if (p case {'name': final String name, 'dependencies': final List<Object?> needs}) {
        // The root package lists dev dependencies too; its runtime ones are under "directDependencies".
        final direct = name == root && p['directDependencies'] is List<Object?>
            ? p['directDependencies'] as List<Object?>
            : needs;
        graph[name] = direct.whereType<String>().toList();
      }
    }
    final seen = <String>{};
    final queue = [root];
    while (queue.isNotEmpty) {
      for (final next in graph[queue.removeLast()] ?? const <String>[]) {
        if (seen.add(next)) queue.add(next);
      }
    }
    return seen;
  }
  throw const FormatException('unexpected output from "dart pub deps --json"');
}

/// Runs the dependency, source and entitlement checks.
Future<void> main() async {
  final result = await Process.run('dart', ['pub', 'deps', '--json'], runInShell: Platform.isWindows);
  if (result.exitCode != 0) {
    report('check_offline', ['dart pub deps failed: ${result.stderr}'], '');
    return;
  }
  final out = '${result.stdout}';
  final packages = runtimePackages(jsonDecode(out.substring(out.indexOf('{'))));
  final sources = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart') && !f.path.endsWith('offline_check.dart'));
  const entitlements = 'macos/Runner/Release.entitlements';
  report('check_offline', [
    ...findNetworkPackages(packages),
    for (final f in sources) ...findNetworkCode(f.path, f.readAsStringSync()),
    ...findNetworkEntitlements(entitlements, File(entitlements).readAsStringSync()),
  ], '${packages.length} runtime packages, ${sources.length} source files, release entitlements');
}
