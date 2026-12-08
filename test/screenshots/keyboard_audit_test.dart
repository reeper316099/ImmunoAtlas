/// Tabs through every screen and checks that each control is reached and shows where focus is.
/// Off by default; run with AUDIT=1. It reads rendered pixels, so run it on macOS.
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/ui/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';

/// Every control a screen reader could press, by node id, with a readable name.
Map<int, String> controls(WidgetTester tester) {
  final found = <int, String>{};
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    final flags = data.flagsCollection;
    if (data.hasAction(ui.SemanticsAction.tap) &&
        flags.isEnabled != ui.Tristate.isFalse &&
        !flags.isHidden &&
        !node.isMergedIntoParent) {
      found[node.id] = [data.label, data.value, data.tooltip].where((s) => s.isNotEmpty).join(' ').split('\n').first;
    }
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  final root = tester.binding.renderViews.first.owner?.semanticsOwner?.rootSemanticsNode;
  if (root != null) visit(root);
  return found;
}

/// The id of the focused node.
int? focused(WidgetTester tester) {
  int? id;
  void visit(SemanticsNode node) {
    if (node.getSemanticsData().flagsCollection.isFocused == ui.Tristate.isTrue) id = node.id;
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  final root = tester.binding.renderViews.first.owner?.semanticsOwner?.rootSemanticsNode;
  if (root != null) visit(root);
  return id;
}

/// How many pixels around [area] are close to [ring].
Future<int> ringPixels(WidgetTester tester, Rect area, Color ring) async {
  var count = 0;
  await tester.runAsync(() async {
    final view = tester.binding.renderViews.first;
    final layer = view.debugLayer;
    if (layer is! OffsetLayer) return;
    final image = await layer.toImage(view.paintBounds);
    final bytes = await image.toByteData();
    if (bytes == null) return;
    final box = area.inflate(16).intersect(Offset.zero & Size(image.width.toDouble(), image.height.toDouble()));
    for (var y = box.top.floor(); y < box.bottom.floor(); y++) {
      for (var x = box.left.floor(); x < box.right.floor(); x++) {
        final i = (y * image.width + x) * 4;
        final r = bytes.getUint8(i), g = bytes.getUint8(i + 1), b = bytes.getUint8(i + 2);
        if ((r - ring.r * 255).abs() < 24 && (g - ring.g * 255).abs() < 24 && (b - ring.b * 255).abs() < 24) count++;
      }
    }
    image.dispose();
  });
  return count;
}

/// Tabs round one screen and records problems.
Future<void> audit(WidgetTester tester, String screen, Tokens t, List<String> problems, List<String> rows) async {
  await tester.pumpAndSettle();
  final expected = <int, String>{...controls(tester)};
  final reached = <int>{};
  final weak = <String>{};
  var repeats = 0;
  for (var i = 0; i < 400 && repeats < 25; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final now = controls(tester);
    expected.addAll(now);
    final id = focused(tester);
    final node = FocusManager.instance.primaryFocus;
    if (id == null || node == null) continue;
    if (!reached.add(id)) {
      repeats++;
      continue;
    }
    repeats = 0;
    final area = node.rect;
    // The header is a gradient, where the ring is white.
    final ring = area.center.dy < 70 ? Tokens.onHeader : t.accent;
    final pixels = await ringPixels(tester, area, ring);
    if (pixels < area.width.clamp(0, 600) + area.height.clamp(0, 600)) {
      weak.add('${now[id] ?? 'unnamed'} ($pixels ring pixels, ${area.width.round()}x${area.height.round()})');
    }
  }
  final missed = {
    for (final e in expected.entries)
      if (!reached.contains(e.key)) e.value,
  };
  rows.add('| $screen | ${reached.length} | ${missed.length} | ${weak.length} |');
  for (final m in missed) {
    problems.add('$screen: not reached by Tab: "$m"');
  }
  for (final w in weak) {
    problems.add('$screen: no clear ring: "$w"');
  }
}

/// Runs the audit in both themes.
void main() {
  final enabled = Platform.environment['AUDIT'] == '1';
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

  for (final dark in [false, true]) {
    testWidgets('keyboard audit, dark=$dark', (tester) async {
      final handle = tester.ensureSemantics();
      final t = dark ? Tokens.dark : Tokens.light;
      final problems = <String>[], rows = <String>[];
      Future<void> open(Finder f) async {
        await tester.ensureVisible(f.first);
        await tester.pumpAndSettle();
        await tester.tap(f.first);
        await tester.pumpAndSettle();
      }

      Future<void> check(String screen) async {
        await audit(tester, screen, t, problems, rows);
        // Back to a pointer-style state so the next screen is reached by tapping.
      }

      await pumpApp(tester, size: const Size(1280, 2400), dark: dark);
      await check('encyclopedia');
      await open(find.text('Show as list'));
      await check('encyclopedia list');
      await open(find.text('Show lineage'));
      await check('lineage');
      await open(find.text('Glossary'));
      await check('glossary');
      await searchFor(tester, 'MHC class II');
      await check('search results');
      await open(find.descendant(of: find.byType(Card), matching: find.byType(ListTile)));
      await check('entry');
      await open(find.byType(ActionChip));
      await check('sources panel');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Close'), findsNothing, reason: 'Esc closes the sources panel');
      await open(nav('Topics'));
      await check('topic list');
      await open(find.text(content.topics.first.title));
      await check('topic');
      await open(nav('Diagrams'));
      await check('diagram gallery');
      await open(find.text(content.diagrams.first.title));
      await check('diagram viewer');
      await open(find.byKey(ValueKey('hotspot-${content.diagrams.first.hotspots.first.elementId}')));
      await check('diagram with side panel');
      await open(nav('Walkthroughs'));
      await check('walkthrough list');
      await open(find.text(content.walkthroughs.first.title));
      await open(find.text('Next'));
      await check('walkthrough');
      await open(nav('Study'));
      await check('flashcards, no deck');
      await open(find.textContaining(content.topics.first.title));
      await open(find.text('Show answer (F)'));
      await check('flashcards, answer shown');
      await open(find.widgetWithText(ChoiceChip, 'Quiz'));
      for (var i = 0; i < 60 && find.byType(DropdownButton<String>).evaluate().isEmpty; i++) {
        await open(find.text('Quiz: ${content.topics[i % content.topics.length].title}'));
      }
      await check('quiz with drop-downs');
      for (var i = 0; i < 60 && find.widgetWithText(OutlinedButton, 'True').evaluate().isEmpty; i++) {
        await open(find.text('Quiz: ${content.topics[i % content.topics.length].title}'));
      }
      await open(find.widgetWithText(OutlinedButton, 'True'));
      await check('quiz, answered');
      await open(find.widgetWithText(ChoiceChip, 'Progress'));
      await check('progress');
      await open(find.widgetWithText(ChoiceChip, 'Flashcards'));
      await open(find.textContaining(content.topics.first.title));
      await open(find.text('Show answer (F)'));
      await open(find.text('3 Good'));
      await open(find.widgetWithText(ChoiceChip, 'Progress'));
      await open(find.text('Reset progress'));
      await check('reset dialog');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Cancel'), findsNothing, reason: 'Esc closes the dialog');
      await open(find.widgetWithText(ChoiceChip, 'Exports'));
      await check('exports');
      await open(nav('About'));
      await check('about');
      // ignore: avoid_print
      print('| Screen | Reached | Missed | No clear ring |\n${rows.join('\n')}\n${problems.join('\n')}');
      handle.dispose();
    }, skip: !enabled);
  }
}
