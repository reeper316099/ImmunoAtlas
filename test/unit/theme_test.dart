/// Text colours must reach 4.5:1 contrast (WCAG 2 relative luminance formula).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/domain/links.dart';
import 'package:immunoatlas/ui/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05, y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

/// Runs contrast and link tests.
void main() {
  for (final (name, t) in [('light', Tokens.light), ('dark', Tokens.dark)]) {
    test('$name theme text contrast', () {
      for (final background in [t.bg, t.surface, t.surface2]) {
        for (final ink in [t.text, t.textMuted, t.primary]) {
          expect(contrast(ink, background), greaterThanOrEqualTo(4.5), reason: '$ink on $background');
        }
      }
      expect(contrast(t.onAccentFill, t.accentFill), greaterThanOrEqualTo(4.5));
    });
  }
  test('adjusted text styles keep a font family', () {
    for (final b in Brightness.values) {
      final styles = buildTheme(b).textTheme;
      for (final style in [styles.bodyLarge, styles.bodyMedium, styles.bodySmall]) {
        expect(style?.fontFamily, isNotNull);
      }
    }
  });
  test('white header text contrast', () {
    for (final c in Tokens.header) {
      expect(contrast(Colors.white, c), greaterThanOrEqualTo(4.5));
    }
  });

  test('only https links to listed hosts may be opened', () {
    expect(isAllowedLink('https://europepmc.org/article/PMC/PMC6156898'), isTrue);
    for (final bad in [
      'http://europepmc.org/x',
      'https://example.com',
      'https://europepmc.org.evil.com/x',
      'https://user@europepmc.org/x',
      'https://europepmc.org:8080/x',
      'file:///etc/passwd',
      'javascript:alert(1)',
      'not a url',
    ]) {
      expect(isAllowedLink(bad), isFalse, reason: bad);
    }
  });
}
