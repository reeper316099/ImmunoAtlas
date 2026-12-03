/// Topic pages on the real content.
library;

import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

/// Runs topic page tests.
void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;

  for (final scale in [1.0, 2.0]) {
    testWidgets('every topic opens at ${(scale * 100).round()}% text and links to a diagram', (tester) async {
      await pumpApp(tester, textScale: scale);
      final content = realContent();
      expect(content.topics.length, greaterThanOrEqualTo(4));
      for (final t in content.topics) {
        await tester.tap(nav('Topics'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(t.title));
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.title));
        await tester.pumpAndSettle();
        final link = find.textContaining('Open diagram: ').first;
        await tester.ensureVisible(link);
        await tester.pumpAndSettle();
        await tester.tap(link);
        await tester.pumpAndSettle();
        expect(find.text('Export PNG'), findsOneWidget);
        expect(tester.takeException(), isNull, reason: t.id);
      }
    });
  }

  testWidgets('topics that touch disease carry the medical advice banner', (tester) async {
    await pumpApp(tester);
    for (final t in realContent().topics) {
      await tester.tap(nav('Topics'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.title));
      await tester.pumpAndSettle();
      // Each current topic cites at least one entry tagged as touching disease.
      expect(find.textContaining('not medical advice', findRichText: true), findsWidgets, reason: t.id);
    }
  });
}
