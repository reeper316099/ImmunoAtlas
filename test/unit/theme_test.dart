/// Text colours must reach 4.5:1 contrast (WCAG 2 relative luminance formula).
library;

import 'dart:io';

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
    final backgrounds = {'bg': t.bg, 'surface': t.surface, 'surface2': t.surface2};
    void check(Map<String, Color> inks, double minimum) {
      for (final MapEntry(key: ground, value: background) in backgrounds.entries) {
        for (final MapEntry(key: role, value: ink) in inks.entries) {
          final ratio = contrast(ink, background);
          if (Platform.environment['CONTRAST'] == '1') {
            // ignore: avoid_print
            print('$name $role on $ground ${ratio.toStringAsFixed(2)} (needs $minimum)');
          }
          expect(ratio, greaterThanOrEqualTo(minimum), reason: '$name $role on $ground');
        }
      }
    }

    test('$name theme text contrast', () {
      check({
        'text': t.text,
        'textMuted': t.textMuted,
        'primary': t.primary,
        'secondary': t.secondary,
        'success': t.success,
        'warning': t.warning,
        'danger': t.danger,
      }, 4.5);
      expect(contrast(t.onAccentFill, t.accentFill), greaterThanOrEqualTo(4.5));
      expect(contrast(t.onPrimary, t.primary), greaterThanOrEqualTo(4.5));
      expect(contrast(t.text, t.primarySoft), greaterThanOrEqualTo(4.5));
      expect(contrast(t.text, t.secondarySoft), greaterThanOrEqualTo(4.5));
    });
    test('$name theme edges, focus ring and family dots reach 3:1', () {
      check({
        'control': t.control,
        'focus': t.accent,
        'granulocytes': t.granulocytes,
        'monocytes': t.monocytes,
        'lymphocytes': t.lymphocytes,
        'otherCells': t.otherCells,
      }, 3);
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
