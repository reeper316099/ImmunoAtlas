/// Text colours must reach 4.5:1 contrast and edges 3:1 (WCAG 2 relative luminance formula).
/// Run with CONTRAST=1 to print every pair.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/domain/links.dart';
import 'package:immunoatlas/domain/models/diagram.dart';
import 'package:immunoatlas/ui/diagrams/painter.dart';
import 'package:immunoatlas/ui/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';

/// Contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05, y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

/// Checks one pair and prints it when asked.
void pair(String name, Color ink, Color ground, double minimum) {
  final ratio = contrast(ink, ground);
  if (Platform.environment['CONTRAST'] == '1') {
    // ignore: avoid_print
    print('| $name | ${ratio.toStringAsFixed(2)} | $minimum |');
  }
  expect(ratio, greaterThanOrEqualTo(minimum), reason: name);
}

/// Runs contrast and link tests.
void main() {
  for (final (name, t) in [('light', Tokens.light), ('dark', Tokens.dark)]) {
    final backgrounds = {'bg': t.bg, 'surface': t.surface, 'surface2': t.surface2};
    void check(Map<String, Color> inks, double minimum) {
      for (final MapEntry(key: ground, value: background) in backgrounds.entries) {
        for (final MapEntry(key: role, value: ink) in inks.entries) {
          pair('$name $role on $ground', ink, background, minimum);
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
      pair('$name highlighted search word', t.onAccentFill, t.accentFill, 4.5);
      pair('$name selected navigation and primary button', t.onPrimary, t.primary, 4.5);
      pair('$name erase button', t.surface, t.danger, 4.5);
      pair('$name toast and tooltip', t.surface, t.text, 4.5);
      pair('$name text on primarySoft', t.text, t.primarySoft, 4.5);
      pair('$name text on secondarySoft', t.text, t.secondarySoft, 4.5);
      pair('$name progress bar on its track', t.primary, t.surface3, 3);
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
  // A label sits on the last filled shape drawn under its centre, or on the card.
  test('every diagram label is readable on what is behind it', () {
    for (final (name, t) in [('light', Tokens.light), ('dark', Tokens.dark)]) {
      final seen = <(ColorRole, ColorRole)>{};
      for (final d in realContent().diagrams) {
        for (final (i, e) in d.elements.indexed) {
          if (e.kind != ShapeKind.text) continue;
          var ground = ColorRole.surface;
          for (final under in d.elements.take(i)) {
            final fill = under.fill;
            if (under.kind == ShapeKind.text || under.kind == ShapeKind.arrow || fill == null) continue;
            if (rectOf(under).contains(Offset(e.points[0], e.points[1]))) ground = fill;
          }
          seen.add((e.fill ?? ColorRole.ink, ground));
        }
      }
      for (final (ink, ground) in seen) {
        pair('$name diagram ${ink.name} label on ${ground.name}', roleColor(ink, t), roleColor(ground, t), 4.5);
      }
    }
  });

  test('adjusted text styles keep a font family', () {
    for (final b in Brightness.values) {
      final styles = buildTheme(b).textTheme;
      for (final style in [styles.bodyLarge, styles.bodyMedium, styles.bodySmall]) {
        expect(style?.fontFamily, isNotNull);
      }
    }
  });
  test('white header text contrast', () {
    for (final (i, c) in Tokens.header.indexed) {
      pair('both themes header text, gradient end ${i + 1}', Tokens.onHeader, c, 4.5);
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
