/// The shared components render in both themes and the keyboard ring follows focus.
library;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/dev/component_gallery.dart';
import 'package:immunoatlas/ui/theme/components.dart';
import 'package:material_ui/material_ui.dart';

/// The coral outline drawn by FocusRing.
final Finder ring = find.descendant(of: find.byType(FocusRing), matching: find.byType(DecoratedBox));

/// Runs component tests.
void main() {
  for (final dark in [false, true]) {
    testWidgets('gallery lays out without errors, dark=$dark', (tester) async {
      tester.view
        ..physicalSize = const Size(1100, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(GalleryApp(dark: dark));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a card shows a ring for keyboard focus only', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LiftCard(onTap: () => taps++, child: const Text('Card')),
        ),
      ),
    );
    await tester.tap(find.text('Card'));
    await tester.pumpAndSettle();
    expect(ring, findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(ring, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(taps, 2);
  });
}
