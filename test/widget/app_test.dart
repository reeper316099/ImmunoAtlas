/// The main flows on the real content.
library;

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/app.dart';
import 'package:immunoatlas/data/content_loader.dart';
import 'package:immunoatlas/data/progress_store.dart';
import 'package:immunoatlas/domain/models/entry.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';

/// A heading with exactly this text.
Finder title(String text) => find.descendant(of: find.byType(Semantics), matching: find.text(text));

/// Scrolls the page until [finder] is on screen, then taps it.
Future<void> scrollTap(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 250, scrollable: find.byType(Scrollable).last);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Runs the flow tests.
void main() {
  // A tap that lands off screen must fail, not just warn.
  WidgetController.hitTestWarningShouldBeFatal = true;

  testWidgets('browse, open an entry, see its draft status and source, follow a relation', (tester) async {
    final opened = await pumpApp(tester);
    expect(find.text('Neutrophil'), findsOneWidget);
    await scrollTap(tester, find.text('Macrophage'));
    expect(find.textContaining('not yet checked by a person'), findsOneWidget);

    await scrollTap(tester, find.widgetWithText(ActionChip, 'Source: Innate immunity').first);
    expect(find.text('License: CC BY 4.0'), findsOneWidget);
    await tester.tap(find.text('Open in your web browser'));
    expect(opened, ['https://europepmc.org/article/PMC/PMC6156898']);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('License: CC BY 4.0'), findsNothing);

    await scrollTap(tester, find.widgetWithText(ActionChip, 'Presents antigen to: T cell'));
    expect(find.textContaining('also: T lymphocyte'), findsOneWidget);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(title('Macrophage'), findsOneWidget);
  });

  testWidgets('search groups results, explains them, handles no results', (tester) async {
    await pumpApp(tester);
    await searchFor(tester, 'mhc ii');
    expect(find.text('Search results'), findsOneWidget);
    expect(find.text('Molecules'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('another name for this entry')), findsOneWidget);
    // The explanation also opens from its button, without opening the entry.
    await tester.tap(find.text('Why?').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('another name for this entry'), findsOneWidget);
    expect(find.text('Search results'), findsOneWidget);
    await searchFor(tester, 'qqqqqq');
    expect(find.textContaining('No results for "qqqqqq"'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Search results'), findsNothing);
  });

  for (final platform in [TargetPlatform.macOS, TargetPlatform.linux]) {
    testWidgets('shortcuts keep working after navigating on ${platform.name}', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      final command = platform == TargetPlatform.macOS ? LogicalKeyboardKey.metaLeft : LogicalKeyboardKey.controlLeft;
      await pumpApp(tester, dark: false);
      // Opening a card removes the focused widget; the shortcuts must survive that.
      await scrollTap(tester, find.text('Neutrophil'));
      expect(find.textContaining('not yet checked'), findsOneWidget);
      await chord(tester, LogicalKeyboardKey.altLeft, LogicalKeyboardKey.arrowLeft);
      expect(find.textContaining('not yet checked'), findsNothing);
      await chord(tester, LogicalKeyboardKey.altLeft, LogicalKeyboardKey.arrowRight);
      expect(find.textContaining('not yet checked'), findsOneWidget);
      await chord(tester, command, LogicalKeyboardKey.keyD);
      expect(Theme.of(tester.element(find.byType(Scaffold))).brightness, Brightness.dark);
      await chord(tester, command, LogicalKeyboardKey.keyK);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'search');
      debugDefaultTargetPlatformOverride = null;
    });
  }

  testWidgets('keyboard alone can open an entry', (tester) async {
    await pumpApp(tester);
    for (var i = 0; i < 40 && find.textContaining('not yet checked').evaluate().isEmpty; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus?.context;
      final inCard = focused?.findAncestorWidgetOfExactType<Card>() != null;
      if (inCard) {
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
      }
    }
    expect(find.textContaining('not yet checked'), findsOneWidget);
  });

  testWidgets('glossary, lineage, disease banner, sources differ, About', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Show lineage'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(OutlinedButton, 'Hematopoietic stem cell'), findsOneWidget);
    expect(find.byType(Table), findsOneWidget);
    await tester.tap(find.text('Glossary'));
    await tester.pumpAndSettle();
    expect(find.text('Acquired immunity'), findsOneWidget);
    expect(find.text('See Adaptive immunity'), findsOneWidget);

    await searchFor(tester, 'autoimmunity');
    await tester.tap(find.byType(ListTile).last);
    await searchFor(tester, 'autoimmunity');
    await tester.tap(find.descendant(of: find.byType(Card), matching: find.byType(ListTile)).first);
    await tester.pumpAndSettle();
    expect(find.textContaining('not medical advice'), findsOneWidget);

    await searchFor(tester, 'mhc class ii');
    await tester.tap(find.descendant(of: find.byType(Card), matching: find.byType(ListTile)).first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.textContaining('Sources differ'),
      200,
      scrollable: find.byType(Scrollable).last,
    );

    await tester.tap(nav('About'));
    await tester.pumpAndSettle();
    expect(find.textContaining('single review article'), findsOneWidget);
  });

  for (final scale in [1.5, 2.0]) {
    testWidgets('no overflow at ${(scale * 100).round()}% text on the main pages', (tester) async {
      await pumpApp(tester, textScale: scale);
      expect(tester.takeException(), isNull);
      for (final step in <Future<void> Function()>[
        () => tester.tap(find.text('Show lineage')),
        () => searchFor(tester, 'cell'),
        () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
        () => tester.tap(nav('About')),
        () => searchFor(tester, 'MHC class II'),
        () => tester.tap(find.descendant(of: find.byType(Card), matching: find.byType(ListTile)).first),
      ]) {
        await step();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('About states our licence and opens the package notices', (tester) async {
    await pumpApp(tester);
    await tester.tap(nav('About'));
    await tester.pumpAndSettle();
    await scrollTap(tester, find.text('Open-source licences'));
    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('every entry page builds', (tester) async {
    await pumpApp(tester);
    for (final Entry e in realContent().entries) {
      await searchFor(tester, e.title);
      await tester.tap(find.descendant(of: find.byType(Card), matching: find.byType(ListTile)).first);
      await tester.pumpAndSettle();
      expect(title(e.title), findsOneWidget, reason: e.id);
      expect(tester.takeException(), isNull, reason: e.id);
    }
  });

  testWidgets('content failure shows details in debug builds', (tester) async {
    await tester.pumpWidget(const ImmunoAtlasApp(content: ContentFailed('boom')));
    expect(find.textContaining('boom'), findsOneWidget);
  });

  testWidgets('dark mode choice is saved to disk', (tester) async {
    final dir = Directory.systemTemp.createTempSync('immunoatlas_app');
    addTearDown(() => dir.deleteSync(recursive: true));
    final store = ProgressStore(dir);
    tester.view
      ..physicalSize = const Size(1100, 720)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ImmunoAtlasApp(content: const ContentFailed('x'), store: store));
    await tester.tap(find.text('Dark mode'));
    // The write uses real file access, so alternate real waiting with pumping.
    final file = File('${dir.path}/progress.json');
    for (var i = 0; i < 100 && !file.existsSync(); i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
    final saved = await tester.runAsync(store.load);
    expect(saved?.progress.darkMode, isTrue);
  });
}
