/// Contrast, labels, large text and keyboard reach on every destination.
library;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/domain/navigation/routes.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';

/// Opens the first item of a list destination so detail pages are checked too.
Future<void> openFirst(WidgetTester tester, Destination d) async {
  final content = realContent();
  final title = switch (d) {
    Destination.topics => content.topics.first.title,
    Destination.diagrams => content.diagrams.first.title,
    Destination.walkthroughs => content.walkthroughs.first.title,
    _ => null,
  };
  if (title == null) return;
  await tester.tap(find.text(title));
  await tester.pumpAndSettle();
}

/// Runs the checks.
void main() {
  for (final dark in [false, true]) {
    for (final d in Destination.values) {
      testWidgets('${d.title} has readable contrast and labelled controls, ${dark ? 'dark' : 'light'}', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpApp(tester, dark: dark);
        for (final step in [() async => tester.tap(nav(d.title)), () => openFirst(tester, d)]) {
          await step();
          await tester.pumpAndSettle();
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        }
        handle.dispose();
      });
    }
  }

  for (final scale in [1.5, 2.0]) {
    testWidgets('no destination overflows at ${(scale * 100).round()}% text', (tester) async {
      await pumpApp(tester, textScale: scale);
      for (final d in Destination.values) {
        await tester.ensureVisible(nav(d.title));
        await tester.tap(nav(d.title));
        await tester.pumpAndSettle();
        await openFirst(tester, d);
        expect(tester.takeException(), isNull, reason: d.title);
      }
    });
  }

  testWidgets('Tab and Enter alone reach every destination', (tester) async {
    await pumpApp(tester);
    for (final d in Destination.values.reversed) {
      var reached = false;
      for (var i = 0; i < 200 && !reached; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final tile = FocusManager.instance.primaryFocus?.context?.findAncestorWidgetOfExactType<ListTile>();
        reached = switch (tile?.title) {
          Text(:final data) => data == d.title,
          _ => false,
        };
      }
      expect(reached, isTrue, reason: d.title);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
    }
  });
}
