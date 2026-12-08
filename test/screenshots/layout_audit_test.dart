/// Opens every screen at each window size, pixel density and text size and reports layout errors.
/// Off by default; run with AUDIT=1. With SHOTS_DIR set it also saves pictures.
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';

/// Window sizes in logical pixels with their pixel density.
const List<(String, Size, double)> windows = [
  ('smallest', Size(1100, 720), 1),
  ('smallest-hidpi', Size(1100, 720), 2),
  ('large', Size(2560, 1440), 1),
];

/// Runs the audit.
void main() {
  final enabled = Platform.environment['AUDIT'] == '1';
  final shots = Platform.environment['SHOTS_DIR'];
  final content = realContent();

  setUpAll(() async {
    if (!enabled) return;
    final loader = FontLoader('Roboto');
    for (final file in ['Arial.ttf', 'Arial Bold.ttf']) {
      loader.addFont(
        Future.value(ByteData.sublistView(File('/System/Library/Fonts/Supplemental/$file').readAsBytesSync())),
      );
    }
    await loader.load();
    await (FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  for (final (window, size, density) in windows) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('$window at ${(scale * 100).round()}% text', (tester) async {
        final problems = <String>[];
        var screens = 0;
        await pumpApp(tester, size: size, textScale: scale);
        tester.view
          ..devicePixelRatio = density
          ..physicalSize = size * density;
        await tester.pumpAndSettle();

        Future<void> check(String name) async {
          screens++;
          Object? e;
          while ((e = tester.takeException()) != null) {
            problems.add('$name: ${e.toString().split('\n').first}');
          }
          if (shots == null || density != 1 || scale == 1.5) return;
          await tester.runAsync(() async {
            final view = tester.binding.renderViews.first;
            final layer = view.debugLayer;
            if (layer is! OffsetLayer) return;
            final image = await layer.toImage(view.paintBounds);
            final data = await image.toByteData(format: ui.ImageByteFormat.png);
            if (data != null) {
              File('$shots/$window-${(scale * 100).round()}-$name.png').writeAsBytesSync(data.buffer.asUint8List());
            }
            image.dispose();
          });
        }

        Future<void> open(String name, Finder f) async {
          if (f.evaluate().isEmpty) {
            await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).last, maxScrolls: 80);
          }
          await tester.ensureVisible(f.first);
          await tester.pumpAndSettle();
          await tester.tap(f.first);
          await tester.pumpAndSettle();
          await check(name);
        }

        await check('encyclopedia');
        await open('list-view', find.text('Show as list'));
        await open('lineage', find.text('Show lineage'));
        await open('glossary', find.text('Glossary'));
        await searchFor(tester, 'MHC class II');
        await check('search');
        await open('why', find.text('Why?'));
        await open('entry', find.descendant(of: find.byType(Card), matching: find.byType(ListTile)));
        await open('sources', find.byType(ActionChip));
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        await searchFor(tester, 'qqqqqq');
        await check('search-empty');
        await searchFor(tester, '');
        for (final t in content.topics) {
          await open('topics', nav('Topics'));
          await open('topic-${t.id}', find.text(t.title));
        }
        for (final d in content.diagrams) {
          await open('diagrams', nav('Diagrams'));
          await open('diagram-${d.id}', find.text(d.title));
          await open('diagram-text-${d.id}', find.text('Show text description'));
          await open('diagram-panel-${d.id}', find.byKey(ValueKey('hotspot-${d.hotspots.first.elementId}')));
        }
        for (final w in content.walkthroughs) {
          await open('walkthroughs', nav('Walkthroughs'));
          await open('walkthrough-${w.id}', find.text(w.title));
          await open('transcript-${w.id}', find.text('Show transcript'));
        }
        await open('study', nav('Study'));
        await open('deck', find.textContaining(content.topics.first.title));
        await open('flipped', find.text('Show answer (F)'));
        await open('rated', find.text('3 Good'));
        await open('quiz-tab', find.widgetWithText(ChoiceChip, 'Quiz'));
        await open('quiz', find.text('Quiz: ${content.topics.first.title}'));
        await open('progress', find.widgetWithText(ChoiceChip, 'Progress'));
        await open('reset-dialog', find.text('Reset progress'));
        await open('erased', find.text('Erase'));
        await open('exports', find.widgetWithText(ChoiceChip, 'Exports'));
        await open('about', nav('About'));
        // ignore: avoid_print
        print('| $window | ${(scale * 100).round()}% | $screens | ${problems.length} |\n${problems.join('\n')}');
      }, skip: !enabled);
    }
  }
}
