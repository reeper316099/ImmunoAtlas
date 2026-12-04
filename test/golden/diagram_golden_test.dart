/// Pictures of every diagram, compared pixel by pixel. macOS only; text is drawn as blocks by the test font.
/// Update after an intended change: flutter test --update-goldens test/golden
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/ui/diagrams/painter.dart';
import 'package:immunoatlas/ui/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';

/// Runs one comparison per diagram and theme.
void main() {
  for (final d in realContent().diagrams) {
    for (final brightness in Brightness.values) {
      testWidgets('${d.id} ${brightness.name}', (tester) async {
        tester.view
          ..physicalSize = Size(d.width, d.height)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildTheme(brightness),
            home: Builder(
              builder: (context) => Material(
                child: CustomPaint(
                  size: Size.infinite,
                  painter: DiagramPainter(
                    diagram: d,
                    tokens: tokensOf(context),
                    hidden: const {},
                    progress: d.steps.length.toDouble(),
                    textScaler: TextScaler.noScaling,
                    fontFamily: null,
                    highlight: const {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('images/${d.id}-${brightness.name}.png'));
      }, skip: !Platform.isMacOS);
    }
  }
}
