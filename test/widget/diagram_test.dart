/// The diagram viewer on the real diagrams.
library;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';

/// Opens the gallery and then one diagram.
Future<void> openDiagram(WidgetTester tester, String title) async {
  await tester.tap(nav('Diagrams'));
  await tester.pumpAndSettle();
  await press(tester, find.text(title));
}

/// A hotspot button by element id.
Finder hotspot(String id) => find.byKey(ValueKey('hotspot-$id'));

/// Scrolls to a control and taps it.
Future<void> press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Runs viewer tests.
void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;
  const antigen = 'Antigen presentation: MHC class I and class II';

  testWidgets('hotspot opens a side panel that leads to the entry, and the entry links back', (tester) async {
    await pumpApp(tester);
    await openDiagram(tester, antigen);
    await press(tester, hotspot('mhc2'));
    expect(find.text('Close panel'), findsOneWidget);
    await press(tester, find.text('Open entry'));
    expect(find.textContaining('not yet checked'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.widgetWithText(OutlinedButton, antigen),
      250,
      scrollable: find.byType(Scrollable).last,
    );
  });

  testWidgets('steps hide later parts; layers toggle; text description lists facts', (tester) async {
    await pumpApp(tester);
    await openDiagram(tester, antigen);
    expect(hotspot('cd8'), findsOneWidget);
    await press(tester, find.text('Previous step'));
    expect(hotspot('cd8'), findsNothing);
    expect(find.textContaining('Step 2 of 3'), findsOneWidget);
    await press(tester, find.text('Layer: shapes'));
    expect(hotspot('mhc1'), findsNothing);
    await press(tester, find.text('Show text description'));
    expect(find.textContaining('• MHC class I molecules are found on all nucleated cells.'), findsOneWidget);
  });

  testWidgets('hotspots are labelled for screen readers and reachable by keyboard in reading order', (tester) async {
    await pumpApp(tester);
    await openDiagram(tester, antigen);
    final diagram = realContent().diagrams.firstWhere((d) => d.title == antigen);
    for (final h in diagram.hotspots) {
      expect(find.bySemanticsLabel(h.label), findsOneWidget);
    }
    final reached = <String>[];
    for (var i = 0; i < 60; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final key = FocusManager.instance.primaryFocus?.context?.findAncestorWidgetOfExactType<InkWell>()?.key;
      if (key is ValueKey<String> && !reached.contains(key.value)) reached.add(key.value);
    }
    // Focus follows the picture: top to bottom, then left to right.
    expect(reached, ['hotspot-cd8', 'hotspot-cd4', 'hotspot-mhc1', 'hotspot-mhc2']);
  });

  testWidgets('export produces a PNG', (tester) async {
    Uint8List? saved;
    String? name;
    await pumpApp(
      tester,
      savePng: (bytes, suggested) async {
        saved = bytes;
        name = suggested;
        return 'Saved';
      },
    );
    await openDiagram(tester, antigen);
    await tester.ensureVisible(find.text('Export PNG'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Export PNG'));
    // Image encoding is real asynchronous work.
    for (var i = 0; i < 100 && saved == null; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
    expect(saved?.sublist(0, 4), [0x89, 0x50, 0x4e, 0x47]);
    expect(name, 'antigen-presentation.png');
  });

  for (final scale in [1.0, 1.5, 2.0]) {
    testWidgets('viewer pages at ${(scale * 100).round()}% text do not overflow', (tester) async {
      await pumpApp(tester, textScale: scale);
      for (final d in realContent().diagrams) {
        await openDiagram(tester, d.title);
        await press(tester, hotspot(d.hotspots.first.elementId));
        expect(tester.takeException(), isNull, reason: d.id);
      }
    });
  }
}
