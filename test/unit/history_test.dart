/// Back and forward behaviour.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/domain/navigation/history.dart';

/// Runs history tests.
void main() {
  test('back, forward and truncation', () {
    final h = History('a')
      ..go('b')
      ..go('c')
      ..back();
    expect(h.current, 'b');
    h.forward();
    expect(h.current, 'c');
    h
      ..back()
      ..back()
      ..back();
    expect(h.current, 'a');
    h.go('d');
    expect(h.canGoForward, isFalse);
    h.back();
    expect(h.current, 'a');
  });

  test('revisiting the current place adds nothing', () {
    final h = History('a')..go('a');
    expect(h.canGoBack, isFalse);
  });
}
