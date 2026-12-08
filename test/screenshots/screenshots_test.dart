/// Renders the main screens to docs/screenshots. Off by default; run with SCREENSHOTS=1 on macOS.
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/dev/component_gallery.dart';
import 'package:immunoatlas/domain/models/diagram.dart';
import 'package:immunoatlas/ui/diagrams/painter.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';

/// Saves the current screen.
Future<void> shoot(WidgetTester tester, String name) async {
  // Tests draw shadows as solid outlines unless asked not to; turn real shadows on for the picture.
  debugDisableShadows = false;
  void repaint(RenderObject o) {
    o.markNeedsPaint();
    o.visitChildren(repaint);
  }

  repaint(tester.binding.renderViews.first);
  await tester.pump();
  await tester.runAsync(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data != null) {
      final folder = Platform.environment['SHOTS_DIR'] ?? 'docs/screenshots';
      File('$folder/$name.png').writeAsBytesSync(data.buffer.asUint8List());
    }
  });
  debugDisableShadows = true;
}

/// Captures light and dark versions of each screen.
void main() {
  final enabled = Platform.environment['SCREENSHOTS'] == '1';

  setUpAll(() async {
    if (!enabled) return;
    final loader = FontLoader('Roboto');
    for (final file in ['Arial.ttf', 'Arial Bold.ttf']) {
      final bytes = File('/System/Library/Fonts/Supplemental/$file').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
    final icons = FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });

  test('how many diagram labels must shrink at larger text, with a real font', () {
    for (final scale in [1.0, 1.5, 2.0]) {
      var total = 0, shrunk = 0;
      var smallest = 1.0;
      for (final d in realContent().diagrams) {
        for (final e in d.elements.where((e) => e.kind == ShapeKind.text)) {
          final fitted = fitLabel(e, Colors.black, TextScaler.linear(scale), 'Roboto');
          total++;
          if (fitted.scale < 0.999) shrunk++;
          if (fitted.scale < smallest) smallest = fitted.scale;
          fitted.painter.dispose();
        }
      }
      // ignore: avoid_print
      print(
        'at ${scale}x: $shrunk of $total labels shrunk; worst keeps ${(smallest * 100).round()}% of requested size',
      );
    }
  }, skip: !enabled);

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';
    testWidgets('component gallery in $mode mode', (tester) async {
      tester.view
        ..physicalSize = const Size(1280, 1500)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(RepaintBoundary(child: GalleryApp(dark: dark)));
      await tester.pumpAndSettle();
      await shoot(tester, 'components-$mode');
    }, skip: !enabled);
  }

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';
    testWidgets('diagrams in $mode mode', (tester) async {
      await pumpApp(tester, size: const Size(1280, 1100), dark: dark);
      await tester.tap(nav('Diagrams'));
      await tester.pumpAndSettle();
      for (final d in realContent().diagrams) {
        await tester.ensureVisible(find.text(d.title));
        await tester.pumpAndSettle();
        await tester.tap(find.text(d.title));
        await tester.pumpAndSettle();
        await shoot(tester, 'diagram-${d.id}-$mode');
        await tester.tap(nav('Diagrams'));
        await tester.pumpAndSettle();
      }
    }, skip: !enabled);
  }

  testWidgets('smallest window, normal and large text', (tester) async {
    for (final scale in [1.0, 2.0]) {
      await pumpApp(tester, textScale: scale);
      await shoot(tester, 'browse-min-window-text-${(scale * 100).round()}');
      await tester.pumpWidget(const SizedBox());
    }
  }, skip: !enabled);

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';
    testWidgets('screens in $mode mode', (tester) async {
      await pumpApp(tester, size: const Size(1280, 800), dark: dark);
      await shoot(tester, 'browse-$mode');
      await tester.tap(find.text('Show lineage'));
      await tester.pumpAndSettle();
      await shoot(tester, 'lineage-$mode');
      await searchFor(tester, 'MHC class II');
      await shoot(tester, 'search-$mode');
      await tester.tap(find.descendant(of: find.byType(Card), matching: find.byType(ListTile)).first);
      await tester.pumpAndSettle();
      await shoot(tester, 'entry-$mode');
      await tester.tap(nav('Topics'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(realContent().topics.first.title));
      await tester.pumpAndSettle();
      await shoot(tester, 'topic-$mode');
      await tester.tap(nav('Walkthroughs'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(realContent().walkthroughs.first.title));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await shoot(tester, 'walkthrough-$mode');
      await tester.tap(nav('Study'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining(realContent().topics.first.title).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show answer (F)'));
      await tester.pumpAndSettle();
      await shoot(tester, 'flashcards-$mode');
      await tester.tap(find.widgetWithText(ChoiceChip, 'Quiz'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quiz: ${realContent().topics.first.title}'));
      await tester.pumpAndSettle();
      await shoot(tester, 'quiz-$mode');
      await tester.tap(find.widgetWithText(ChoiceChip, 'Progress'));
      await tester.pumpAndSettle();
      await shoot(tester, 'progress-$mode');
      await tester.tap(nav('About'));
      await tester.pumpAndSettle();
      await shoot(tester, 'about-$mode');
    }, skip: !enabled);
  }

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';
    testWidgets('lists, exports and empty states in $mode mode', (tester) async {
      await pumpApp(tester, size: const Size(1280, 800), dark: dark);
      Future<void> go(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await go(find.text('Glossary'));
      await shoot(tester, 'glossary-$mode');
      await searchFor(tester, 'qqqqqq');
      await shoot(tester, 'search-empty-$mode');
      await searchFor(tester, '');
      await go(nav('Topics'));
      await shoot(tester, 'topic-list-$mode');
      await go(nav('Walkthroughs'));
      await shoot(tester, 'walkthrough-list-$mode');
      await go(nav('Study'));
      await shoot(tester, 'study-start-$mode');
      await go(find.widgetWithText(ChoiceChip, 'Exports'));
      await shoot(tester, 'exports-$mode');
    }, skip: !enabled);
  }
}
