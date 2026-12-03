/// Renders the main screens to docs/screenshots. Off by default; run with SCREENSHOTS=1 on macOS.
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';

/// Saves the current screen.
Future<void> shoot(WidgetTester tester, String name) async {
  await tester.runAsync(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data != null) File('docs/screenshots/$name.png').writeAsBytesSync(data.buffer.asUint8List());
  });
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
  });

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
      await tester.tap(nav('About'));
      await tester.pumpAndSettle();
      await shoot(tester, 'about-$mode');
    }, skip: !enabled);
  }
}
