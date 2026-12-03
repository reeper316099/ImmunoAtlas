/// Shell navigation, shortcuts and the content-error state.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/app.dart';
import 'package:immunoatlas/data/content_loader.dart';
import 'package:immunoatlas/domain/models/bundle.dart';
import 'package:material_ui/material_ui.dart';

import '../support/sample_content.dart';

/// Presses a key while holding a modifier.
Future<void> chord(WidgetTester tester, LogicalKeyboardKey modifier, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(modifier);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(modifier);
  await tester.pumpAndSettle();
}

/// The heading of the page being shown.
String? heading(WidgetTester tester) => tester.widget<Text>(find.byKey(const ValueKey('page-heading'))).data;

/// Runs shell tests.
void main() {
  final ready = ContentReady(ContentBundle.fromJson(sampleContent()));

  for (final platform in [TargetPlatform.macOS, TargetPlatform.linux]) {
    testWidgets('shortcuts work on ${platform.name}', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      final command = platform == TargetPlatform.macOS ? LogicalKeyboardKey.metaLeft : LogicalKeyboardKey.controlLeft;
      await tester.pumpWidget(ImmunoAtlasApp(content: ready));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ListTile, 'Study'));
      await tester.pumpAndSettle();
      expect(heading(tester), 'Study');
      await chord(tester, LogicalKeyboardKey.altLeft, LogicalKeyboardKey.arrowLeft);
      expect(heading(tester), 'Encyclopedia');
      await chord(tester, LogicalKeyboardKey.altLeft, LogicalKeyboardKey.arrowRight);
      expect(heading(tester), 'Study');

      Brightness brightness() => Theme.of(tester.element(find.byType(Scaffold))).brightness;
      expect(brightness(), Brightness.light);
      await chord(tester, command, LogicalKeyboardKey.keyD);
      expect(brightness(), Brightness.dark);

      await chord(tester, command, LogicalKeyboardKey.keyK);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'search');
      debugDefaultTargetPlatformOverride = null;
    });
  }

  testWidgets('content failure shows details in debug builds', (tester) async {
    await tester.pumpWidget(const ImmunoAtlasApp(content: ContentFailed('boom')));
    expect(find.textContaining('boom'), findsOneWidget);
  });
}
