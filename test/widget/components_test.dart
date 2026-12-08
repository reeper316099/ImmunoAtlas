/// The shared components render in both themes and the keyboard ring follows focus.
library;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/dev/component_gallery.dart';
import 'package:immunoatlas/ui/diagrams/gallery_page.dart';
import 'package:immunoatlas/ui/encyclopedia/glossary_page.dart';
import 'package:immunoatlas/ui/theme/components.dart';
import 'package:immunoatlas/ui/theme/theme.dart';
import 'package:immunoatlas/ui/topics/topic_pages.dart';
import 'package:immunoatlas/ui/walkthroughs/walkthrough_pages.dart';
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

  testWidgets('a key area shows a ring after the keyboard, not after a click', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Focus(
            focusNode: node,
            child: KeyAreaRing(
              node: node,
              child: const SizedBox(width: 200, height: 100, child: Text('Area')),
            ),
          ),
        ),
      ),
    );
    final outline = find.descendant(of: find.byType(KeyAreaRing), matching: find.byType(DecoratedBox));
    await tester.tap(find.text('Area'));
    node.requestFocus();
    await tester.pumpAndSettle();
    expect(outline, findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await tester.pumpAndSettle();
    expect(outline, findsOneWidget);
    await tester.tap(find.text('Area'));
    await tester.pumpAndSettle();
    expect(outline, findsNothing);
  });

  testWidgets('list pages with nothing to list say so', (tester) async {
    for (final (page, title) in <(Widget, String)>[
      (TopicListPage(topics: const [], onOpen: (_) {}), 'No topics yet'),
      (WalkthroughListPage(walkthroughs: const [], onOpen: (_) {}), 'No walkthroughs yet'),
      (DiagramGalleryPage(diagrams: const [], onOpen: (_) {}), 'No diagrams yet'),
      (GlossaryPage(entries: const [], onOpen: (_) {}), 'No terms yet'),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(Brightness.light),
          home: Scaffold(body: page),
        ),
      );
      expect(find.text(title), findsOneWidget);
    }
  });
}
