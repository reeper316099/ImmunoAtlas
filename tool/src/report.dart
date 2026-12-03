/// Shared exit behaviour for the check tools.
library;

import 'dart:io';

/// Prints the result and sets a failing exit code when there are errors.
void report(String name, List<String> errors, String okSummary) {
  if (errors.isEmpty) {
    stdout.writeln('$name: OK ($okSummary)');
    return;
  }
  stderr.writeln('$name: FAILED with ${errors.length} error(s)');
  errors.forEach(stderr.writeln);
  exitCode = 1;
}
