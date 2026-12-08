/// Walkthrough, flashcard, quiz, dashboard and export screens on the real content.
library;

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/domain/models/study.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';

/// Scrolls to a control and taps it.
Future<void> press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Opens a study tab.
Future<void> openStudy(WidgetTester tester, String tab) async {
  await press(tester, nav('Study'));
  await press(tester, find.widgetWithText(ChoiceChip, tab));
}

/// The number on the "Reviews in total" card.
Finder reviewsInTotal(String count) =>
    find.descendant(of: find.byKey(const ValueKey('stat-reviews')), matching: find.text(count));

/// Runs the tests.
void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;
  final content = realContent();

  for (final scale in [1.0, 2.0]) {
    testWidgets('every walkthrough steps to the end at ${(scale * 100).round()}% text', (tester) async {
      await pumpApp(tester, textScale: scale);
      expect(content.walkthroughs.length, greaterThanOrEqualTo(3));
      for (final w in content.walkthroughs) {
        await press(tester, nav('Walkthroughs'));
        await press(tester, find.text(w.title));
        for (var i = 1; i < w.steps.length; i++) {
          await press(tester, find.text('Next'));
          expect(tester.takeException(), isNull, reason: '${w.id} step $i');
        }
        await press(tester, find.text('Show transcript'));
        expect(find.textContaining('${w.steps.length}. '), findsOneWidget);
      }
    });
  }

  testWidgets('play advances by itself and pause stops it', (tester) async {
    await pumpApp(tester);
    final w = content.walkthroughs.first;
    await press(tester, nav('Walkthroughs'));
    await press(tester, find.text(w.title));
    await tester.tap(find.text('Play'));
    for (var i = 0; i <= w.steps.first.seconds * 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.textContaining('Step 2 of'), findsOneWidget);
    await tester.tap(find.text('Pause'));
    await tester.pump(const Duration(seconds: 60));
    expect(find.textContaining('Step 2 of'), findsOneWidget);
  });

  testWidgets('flashcards flip and rate by keyboard, show next due, then reset', (tester) async {
    await pumpApp(tester);
    await openStudy(tester, 'Flashcards');
    await press(tester, find.textContaining(content.topics.first.title).first);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await tester.pumpAndSettle();
    expect(find.text('Show source'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
    await tester.pumpAndSettle();
    expect(find.text('Next review in 1 day.'), findsOneWidget);
    await press(tester, find.widgetWithText(ChoiceChip, 'Progress'));
    expect(reviewsInTotal('1'), findsOneWidget);
    await press(tester, find.text('Reset progress'));
    await press(tester, find.text('Erase'));
    expect(reviewsInTotal('0'), findsOneWidget);
  });

  testWidgets('a whole quiz can be answered and reaches a summary', (tester) async {
    await pumpApp(tester);
    await openStudy(tester, 'Quiz');
    for (final topic in content.topics) {
      await press(tester, find.text('Quiz: ${topic.title}'));
      for (var i = 0; i < 10 && find.textContaining('Finished:').evaluate().isEmpty; i++) {
        final stem = content.questions.firstWhere((q) => find.text(q.stem).evaluate().isNotEmpty);
        switch (stem.body) {
          case MultipleChoice(:final options):
            await press(tester, find.widgetWithText(OutlinedButton, options.first));
          case TrueFalse():
            await press(tester, find.widgetWithText(OutlinedButton, 'True'));
          case Match() || LabelDiagram():
            final pickers = find.byType(DropdownButton<String>).evaluate().length;
            for (var p = 0; p < pickers; p++) {
              final finder = find.byType(DropdownButton<String>).at(p);
              final first = tester.widget<DropdownButton<String>>(finder).items?.first.value;
              tester.widget<DropdownButton<String>>(finder).onChanged?.call(first);
              await tester.pumpAndSettle();
            }
            await press(tester, find.text('Check answer'));
        }
        expect(find.textContaining('Answer: ', findRichText: true), findsOneWidget);
        expect(tester.takeException(), isNull, reason: stem.id);
        final next = find.text('Next question');
        await press(tester, next.evaluate().isEmpty ? find.text('See summary') : next);
      }
      expect(find.textContaining('Finished:'), findsOneWidget);
    }
  });

  testWidgets('CSV and PDF exports produce files', (tester) async {
    final saved = <String, Uint8List>{};
    await pumpApp(
      tester,
      savePng: (bytes, name) async {
        saved[name] = bytes;
        return null;
      },
    );
    await openStudy(tester, 'Exports');
    await press(tester, find.text('Export all flashcards (CSV)'));
    expect(utf8.decode(saved['immunoatlas-flashcards.csv'] ?? []), startsWith('# ImmunoAtlas'));
    for (final t in content.topics) {
      final name = 'study-sheet-${t.id}.pdf';
      await tester.ensureVisible(find.widgetWithText(OutlinedButton, t.title));
      await tester.tap(find.widgetWithText(OutlinedButton, t.title));
      // Drawing thumbnails and writing the PDF are real asynchronous work.
      for (var i = 0; i < 300 && saved[name] == null; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump();
      }
      expect(String.fromCharCodes(saved[name]?.take(5) ?? []), '%PDF-', reason: t.id);
    }
  });
}
